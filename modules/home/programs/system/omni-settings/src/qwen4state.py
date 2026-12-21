"""The Qwen4 EXL3/TabbyAPI server on eclipse: container state, start/stop and logs.

The `qwen4` wrapper owns the container and the model. This only reads Podman's
state, the card's VRAM and TabbyAPI's model list, and calls the wrapper for the
actions, so the page and the command line cannot drift apart.
"""
import glob
import json
import os
import shutil
import subprocess
import urllib.request

CONTAINER = "exl3-rdna4"
MODEL = "Qwen4-35B-A3B-EXL3-3.65bpw"
PORT = 8096


def _which(name):
    path = shutil.which(name)
    if not path:
        raise ValueError(f"{name} isn't on PATH")
    return path


def _run(command, timeout):
    return subprocess.run(command, capture_output=True, text=True, timeout=timeout,
                          stdin=subprocess.DEVNULL)


def _podman(*args, timeout=30):
    return _run([_which("podman"), *args], timeout)


def _qwen4(*args, timeout=900):
    return _run([_which("qwen4"), *args], timeout)


def _vram():
    """The largest card's used and total VRAM, in bytes; (0, 0) without one."""
    used = total = 0
    for dev in glob.glob("/sys/class/drm/card[0-9]*/device"):
        try:
            with open(os.path.join(dev, "mem_info_vram_total")) as f:
                card_total = int(f.read().strip())
            with open(os.path.join(dev, "mem_info_vram_used")) as f:
                card_used = int(f.read().strip())
        except (OSError, ValueError):
            continue
        if card_total > total:
            used, total = card_used, card_total
    return used, total


def _container_env():
    out = _podman("inspect", "--format", "{{json .Config.Env}}", CONTAINER)
    if out.returncode != 0:
        return {}
    try:
        items = json.loads(out.stdout)
    except ValueError:
        return {}
    env = {}
    for item in items:
        if "=" in item:
            key, value = item.split("=", 1)
            env[key] = value
    return env


def _api_model():
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{PORT}/v1/models", timeout=2) as reply:
            data = json.load(reply)
    except (OSError, ValueError):
        return ""
    first = (data.get("data") or [{}])[0] or {}
    return first.get("id", "")


def _context(raw):
    if raw.lower() == "1m":
        return "1M"
    if raw.lower().endswith("k"):
        return raw[:-1] + "K"
    return raw


def status():
    """What the page shows: the container, the API, the card and the presets."""
    running = _podman("container", "exists", CONTAINER).returncode == 0
    env = _container_env() if running else {}
    ps = _podman("ps", "--filter", f"name={CONTAINER}", "--format", "{{.Status}}") if running else None
    model = _api_model()
    mine = model.startswith("Qwen4")
    other = model if model and not mine else ""
    is_qwen = not env.get("MODEL", "").startswith("glimmer")
    used, total = _vram()
    return {
        "running": running,
        "ready": mine,
        "other": other,
        "status": ps.stdout.strip() if ps is not None and ps.returncode == 0 else "",
        "model": model or MODEL,
        "context": _context(env.get("CTX", "256k")) if is_qwen else "256K",
        "split": env.get("SPLIT", "160") if is_qwen else "160",
        "batch": env.get("BATCH", "4") if is_qwen else "4",
        "vram_used": used,
        "vram_total": total,
        "port": PORT,
    }


def act(action):
    """start, start1m or stop, through the same wrapper the terminal uses."""
    if action not in ("start", "start1m", "stop"):
        raise ValueError(f"unknown action: {action}")
    args = ["stop"] if action == "stop" else ["start"] + (["1m"] if action == "start1m" else [])
    try:
        out = _qwen4(*args)
    except subprocess.TimeoutExpired as e:
        raise ValueError("qwen4 took longer than 15 minutes") from e
    text = (out.stdout + out.stderr).strip()
    if out.returncode != 0:
        raise ValueError(text or "qwen4 failed")
    return {"output": text, "status": status()}


def logs():
    """The container's last lines, for the page's log box."""
    out = _podman("logs", "--tail", "120", CONTAINER)
    if out.returncode != 0:
        raise ValueError((out.stderr or out.stdout).strip() or "qwen4 has no logs")
    return (out.stdout + out.stderr).strip()
