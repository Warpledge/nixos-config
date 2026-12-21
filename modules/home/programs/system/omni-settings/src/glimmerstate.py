"""The Muse Glimmer 1.5 EXL3/TabbyAPI server on eclipse: container state, start/stop and logs.

The `glimmer` wrapper owns the container and the model. This only reads Podman's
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
MODELS = ("Muse-Glimmer-1.5-30B-EXL3-3.0bpw", "Muse-Glimmer-1.5-30B-EXL3-3.5bpw")
PORT = 8096

#--- action -> (wrapper arguments, extra environment)
ACTIONS = {
    "start": (["start"], {}),
    "start128": (["start", "128k"], {}),
    "start64": (["start", "64k"], {}),
    "start256": (["start", "256k"], {}),
    "start64nodraft": (["start", "64k"], {"DRAFT": "none"}),
    "stop": (["stop"], {}),
}


def _which(name):
    path = shutil.which(name)
    if not path:
        raise ValueError(f"{name} isn't on PATH")
    return path


def _run(command, timeout, env=None):
    return subprocess.run(command, capture_output=True, text=True, timeout=timeout,
                          stdin=subprocess.DEVNULL, env=env)


def _podman(*args, timeout=30):
    return _run([_which("podman"), *args], timeout)


def _glimmer(*args, env=None, timeout=1800):
    return _run([_which("glimmer"), *args], timeout, env)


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
    """What the page shows: the container, the API, the card and the profile."""
    running = _podman("container", "exists", CONTAINER).returncode == 0
    env = _container_env() if running else {}
    ps = _podman("ps", "--filter", f"name={CONTAINER}", "--format", "{{.Status}}") if running else None
    serving = _api_model()
    mine = serving in MODELS
    other = serving if serving and not mine else ""
    used, total = _vram()
    is_glimmer = env.get("MODEL", "").startswith("glimmer")
    quant = "3.5 bpw" if is_glimmer and env.get("MODEL") == "glimmer35" else "3.0 bpw"
    draft = env.get("DRAFT", "dflash2") if is_glimmer else "dflash2"
    vision = env.get("VISION", "1") != "0" if is_glimmer else True
    context = _context(env.get("CTX", "128k")) if is_glimmer else "128K"
    batch = env.get("BATCH", "1") if is_glimmer else "1"
    return {
        "running": running,
        "ready": mine,
        "other": other,
        "status": ps.stdout.strip() if ps is not None and ps.returncode == 0 else "",
        "model": serving if mine else (MODELS[0] if quant == "3.0 bpw" else MODELS[1]),
        "quant": quant,
        "context": context,
        "batch": batch,
        "draft": draft,
        "vision": vision,
        "vram_used": used,
        "vram_total": total,
        "port": PORT,
    }


def act(action):
    """start presets or stop, through the same wrapper the terminal uses."""
    if action not in ACTIONS:
        raise ValueError(f"unknown action: {action}")
    args, extra = ACTIONS[action]
    env = None
    if extra:
        env = dict(os.environ)
        env.update(extra)
    try:
        out = _glimmer(*args, env=env)
    except subprocess.TimeoutExpired as e:
        raise ValueError("glimmer took longer than 30 minutes") from e
    text = (out.stdout + out.stderr).strip()
    if out.returncode != 0:
        raise ValueError(text or "glimmer failed")
    return {"output": text, "status": status()}


def logs():
    """The container's last lines, for the page's log box."""
    out = _podman("logs", "--tail", "120", CONTAINER)
    if out.returncode != 0:
        raise ValueError((out.stderr or out.stdout).strip() or "glimmer has no logs")
    return (out.stdout + out.stderr).strip()
