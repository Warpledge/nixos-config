#=====================================================================#
# KOKORO VOICE - SHARED SPEECH DAEMON FOR OPENCODE AND CLAUDE CODE
#=====================================================================#
# HTTP over a Unix socket. Both apps post whole replies; this pulls out the
# agent's closing 🔊 line, synthesises it with Kokoro on the CPU and
# plays it through pw-play. One queue and one mute state for every client.
# Contract: modules/home/programs/ai/AGENTS.md, "Shared voice".
import json
import os
import queue
import re
import socketserver
import subprocess
import sys
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler

import numpy as np
import soundfile as sf
import torch
from kokoro import KModel, KPipeline

#----------------------------------------------------------------------#
#-- Configuration (from voice.nix)
#----------------------------------------------------------------------#

WEIGHTS = os.environ["KOKORO_WEIGHTS"]
SOCKET = os.environ["KOKORO_SOCKET"]
PW_PLAY = os.environ["KOKORO_PW_PLAY"]
STATE_FILE = os.environ["KOKORO_STATE"]
VOICES = os.environ["KOKORO_VOICES"].split(",")
DEFAULTS = {
    "voice": os.environ["KOKORO_VOICE"],
    "speed": float(os.environ["KOKORO_SPEED"]),
    "volume": float(os.environ["KOKORO_VOLUME"]),
    "muted": False,
}
SPEEDS = (0.8, 1.0, 1.2, 1.5)
VOLUMES = (0.5, 0.75, 1.0)
REPO = "hexgrad/Kokoro-82M"
SAMPLE_RATE = 24000
MAX_CHARS = 1200  # A spoken line is a few sentences; cap anything longer
MAX_QUEUE = 8

#----------------------------------------------------------------------#
#-- Text: the speak marker and a fallback cleanup
#----------------------------------------------------------------------#

# A line starting 🔊, allowing list, quote or bold markup before it.
# Kept in step with the Claude voice mod's hooks/spoken.ts.
MARKER = re.compile(r"^[\s>*_-]*🔊️?[*_\s:]*(.+?)[*_\s]*$", re.M)


def plain(text):
    """Markdown and symbols out, so a fallback line reads as speech."""
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`([^`]+)`", r"\1", text)
    text = re.sub(r"!?\[([^\]]*)\]\([^)]+\)", r"\1", text)
    text = re.sub(r"https?://\S+", " ", text)
    text = re.sub(r"^\s{0,3}(#{1,6}|>|[-*+]|\d+\.)\s+", "", text, flags=re.M)
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"[*_~|#]", " ", text)
    text = re.sub(r"[\U0001F000-\U0001FAFF☀-➿]", " ", text)
    return re.sub(r"\s+", " ", text).strip()


def spoken(text, kind):
    """A reply speaks its marker, else its first paragraph; other kinds as given."""
    text = str(text or "")
    if kind == "reply":
        found = MARKER.findall(text)
        if found:
            return plain(found[-1])[:MAX_CHARS]
        first = next((p for p in re.split(r"\n\s*\n", MARKER.sub("", text)) if plain(p)), "")
        return plain(first)[:MAX_CHARS]
    return plain(text)[:MAX_CHARS]


#----------------------------------------------------------------------#
#-- Settings (kept across restarts in $XDG_STATE_HOME)
#----------------------------------------------------------------------#


def valid(raw, base):
    out = dict(base)
    if raw.get("voice") in VOICES:
        out["voice"] = raw["voice"]
    for key, allowed in (("speed", SPEEDS), ("volume", VOLUMES)):
        try:
            value = float(raw.get(key, out[key]))
        except (TypeError, ValueError):
            continue
        out[key] = min(allowed, key=lambda a: abs(a - value))
    if isinstance(raw.get("muted"), bool):
        out["muted"] = raw["muted"]
    return out


def load_settings():
    try:
        with open(STATE_FILE) as f:
            return valid(json.load(f), DEFAULTS)
    except (OSError, ValueError):
        return dict(DEFAULTS)


def save_settings(settings):
    os.makedirs(os.path.dirname(STATE_FILE), exist_ok=True)
    tmp = f"{STATE_FILE}.tmp"
    with open(tmp, "w") as f:
        json.dump(settings, f)
    os.replace(tmp, STATE_FILE)


#----------------------------------------------------------------------#
#-- Speech: synthesis thread feeds a player thread
#----------------------------------------------------------------------#


class Speaker:
    def __init__(self):
        torch.set_num_threads(max(1, (os.cpu_count() or 4) // 2))
        model = KModel(
            repo_id=REPO,
            config=f"{WEIGHTS}/config.json",
            model=f"{WEIGHTS}/kokoro-v1_0.pth",
        ).eval()
        # One pipeline per accent: a = American English, b = British English
        self.pipes = {c: KPipeline(lang_code=c, repo_id=REPO, model=model, device="cpu") for c in "ab"}
        self.lock = threading.Lock()
        self.settings = load_settings()
        self.jobs = queue.Queue()
        self.clips = queue.Queue(maxsize=2)
        self.generation = 0  # Bumped by stop; older clips are dropped
        self.player = None
        self.speaking = False
        self.last = ""
        threading.Thread(target=self._synth, daemon=True).start()
        threading.Thread(target=self._play, daemon=True).start()

    def state(self):
        with self.lock:
            return {
                **self.settings,
                "voices": VOICES,
                "speaking": self.speaking,
                "pending": self.jobs.qsize(),
                "last": self.last,
            }

    def update(self, raw):
        with self.lock:
            self.settings = valid(raw, self.settings)
            save_settings(self.settings)
            muted = self.settings["muted"]
        if muted:
            self.stop()
        return self.state()

    def speak(self, text, kind="manual", force=False):
        line = spoken(text, kind)
        with self.lock:
            if not line or (self.settings["muted"] and not force):
                return False
            if kind != "status":
                self.last = line
            if self.jobs.qsize() >= MAX_QUEUE:
                return False
            self.jobs.put((self.generation, line))
        return True

    def replay(self):
        return bool(self.last) and self.speak(self.last, "manual", force=True)

    def stop(self):
        with self.lock:
            self.generation += 1
            while not self.jobs.empty():
                self.jobs.get_nowait()
            player = self.player
        if player and player.poll() is None:
            player.terminate()

    def _synth(self):
        while True:
            gen, line = self.jobs.get()
            with self.lock:
                voice, speed = self.settings["voice"], self.settings["speed"]
            pipe = self.pipes.get(voice[0], self.pipes["a"])
            try:
                # Split on sentence ends so the first sentence plays while the rest renders
                for result in pipe(line, voice=f"{WEIGHTS}/voices/{voice}.pt", speed=speed,
                                   split_pattern=r"(?<=[.!?])\s+"):
                    if gen != self.generation:
                        break
                    if result.audio is not None:
                        self.clips.put((gen, result.audio.numpy()))
            except Exception as error:  # A bad line must not kill the daemon
                print(f"kokoro-voice: synth failed: {error}", file=sys.stderr, flush=True)

    def _play(self):
        while True:
            gen, audio = self.clips.get()
            if gen != self.generation:
                continue
            with tempfile.NamedTemporaryFile(suffix=".wav", dir=os.path.dirname(SOCKET), delete=False) as f:
                path = f.name
            try:
                sf.write(path, np.asarray(audio), SAMPLE_RATE)
                with self.lock:
                    volume = self.settings["volume"]
                    self.speaking = True
                    self.player = subprocess.Popen([PW_PLAY, "--volume", str(volume), path])
                self.player.wait()
            except Exception as error:
                print(f"kokoro-voice: playback failed: {error}", file=sys.stderr, flush=True)
            finally:
                os.unlink(path)
                with self.lock:
                    self.speaking = not self.clips.empty() or not self.jobs.empty()


#----------------------------------------------------------------------#
#-- HTTP over the Unix socket
#----------------------------------------------------------------------#


class Handler(BaseHTTPRequestHandler):
    speaker: Speaker

    def log_message(self, *args):  # Unix sockets have no client address to log
        pass

    def _reply(self, body, status=200):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _body(self):
        size = int(self.headers.get("Content-Length") or 0)
        if not size:
            return {}
        try:
            raw = json.loads(self.rfile.read(min(size, 1 << 20)))
            return raw if isinstance(raw, dict) else {}
        except ValueError:
            return {}

    def do_GET(self):
        if self.path == "/state":
            return self._reply(self.speaker.state())
        self._reply({"error": "not found"}, 404)

    def do_POST(self):
        body, s = self._body(), self.speaker
        if self.path == "/speak":
            kind = body.get("kind") if body.get("kind") in ("reply", "status", "manual") else "manual"
            ok = s.speak(body.get("text", ""), kind, bool(body.get("force")))
            return self._reply({"queued": ok, **s.state()})
        if self.path == "/stop":
            s.stop()
            return self._reply(s.state())
        if self.path == "/replay":
            return self._reply({"queued": s.replay(), **s.state()})
        if self.path == "/settings":
            return self._reply(s.update(body))
        self._reply({"error": "not found"}, 404)


class Server(socketserver.ThreadingMixIn, socketserver.UnixStreamServer):
    daemon_threads = True


def main():
    started = time.time()
    Handler.speaker = Speaker()
    if os.path.exists(SOCKET):
        os.unlink(SOCKET)
    old = os.umask(0o177)  # Socket readable by this user only
    server = Server(SOCKET, Handler)
    os.umask(old)
    print(f"kokoro-voice: ready on {SOCKET} in {time.time() - started:.1f}s", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
