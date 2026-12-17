#!/usr/bin/env python3
"""Local MCP server for desktop screen feedback on Niri/Wayland.

Returns screenshots as MCP image content and sends mouse/keyboard input through
ydotool, so an action and its resulting screen arrive in one tool result. Captures
default to the main Niri output; window-targeted actions focus the matching window.
"""
import base64
import json
import os
import re
import shutil
import subprocess
import sys
import time
import uuid
from pathlib import Path

OUT_DIR = Path("/tmp/opencode/screen-mcp")
LOG_DIR = Path("/tmp/opencode")
SOCK = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")) / ".ydotool_socket"
DEFAULT_OUTPUT = os.environ.get("SCREEN_MCP_OUTPUT") or None
_MAIN_OUTPUT = None
SEQ = 0
TOOLS = [
    {
        "name": "shot",
        "description": (
            "Capture the main monitor (or a region/output of it) and return the PNG image "
            "directly. Region is a grim crop like '0,0 800x900'; output is a Niri output "
            "name like DP-2, or 'all' for every monitor (defaults to SCREEN_MCP_OUTPUT, "
            "then the main output at logical 0,0). Prefer a small crop of the area you care "
            "about: it is much faster and cheaper."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "region": {"type": "string", "description": "grim region 'x,y WxH'"},
                "output": {
                    "type": "string",
                    "description": "Niri output name like DP-2, or 'all' for full layout",
                },
            },
            "additionalProperties": False,
        },
    },
    {
        "name": "act",
        "description": (
            "Send one input action to the focused window, optionally wait for a screen change, "
            "then return the resulting screenshot. Actions: click (moves pointer to x,y), "
            "rawclick (current pointer), move, key (evdev code: 1 Esc, 28 Enter), type (text "
            "entry). Pass window as a title substring to target: if another window has focus, "
            "the matching Niri window is focused first; refuses if none or several match. "
            "Only send input when the user says the desktop is free. wait_change=true blocks "
            "until the crop changes instead of sleeping. Reports the focused window title."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "action": {"type": "string", "enum": ["click", "rawclick", "move", "key", "type"]},
                "x": {"type": "integer"},
                "y": {"type": "integer"},
                "button": {"type": "string", "enum": ["left", "right", "middle"], "default": "left"},
                "key": {"type": "integer", "description": "Linux evdev key code, e.g. 28 Enter"},
                "text": {"type": "string"},
                "window": {
                    "type": "string",
                    "description": "title substring of target window; focuses it if another window has focus",
                },
                "wait_ms": {"type": "integer", "minimum": 0, "default": 250},
                "wait_change": {"type": "boolean", "default": False},
                "timeout_ms": {"type": "integer", "minimum": 100, "maximum": 30000, "default": 3000},
                "interval_ms": {"type": "integer", "minimum": 30, "maximum": 5000, "default": 80},
                "settle_ms": {"type": "integer", "minimum": 0, "maximum": 3000, "default": 100},
                "region": {"type": "string", "description": "crop for the returned screenshot / wait_change"},
                "output": {
                    "type": "string",
                    "description": "Niri output name or 'all'; defaults to main monitor",
                },
                "capture": {"type": "boolean", "default": True},
            },
            "required": ["action"],
            "additionalProperties": False,
        },
    },
    {
        "name": "wait",
        "description": (
            "Wait locally without model turns until a screen condition is met. mode=text polls "
            "tesseract OCR in region/output (defaults to the main monitor) for regex pattern and "
            "returns matched lines plus the final image; mode=change waits until pixels differ "
            "from now and returns the changed image."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "mode": {"type": "string", "enum": ["text", "change"]},
                "pattern": {"type": "string", "description": "regex for text mode"},
                "region": {"type": "string", "description": "grim region 'x,y WxH'"},
                "output": {
                    "type": "string",
                    "description": "Niri output name or 'all'; defaults to main monitor",
                },
                "timeout_s": {"type": "number", "minimum": 0.1, "maximum": 120, "default": 10},
                "interval_ms": {"type": "integer", "minimum": 30, "maximum": 5000, "default": 250},
                "settle_ms": {"type": "integer", "minimum": 0, "maximum": 3000, "default": 100},
            },
            "required": ["mode"],
            "additionalProperties": False,
        },
    },
    {
        "name": "burst",
        "description": (
            "Capture several frames spaced over time in one tool result, optionally first doing "
            "one act action. Pass window as a title substring to target: if another window has "
            "focus, the matching Niri window is focused first. Pass a small region to keep all "
            "frames small; count is capped at 8."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "count": {"type": "integer", "minimum": 1, "maximum": 8, "default": 4},
                "interval_ms": {"type": "integer", "minimum": 30, "maximum": 5000, "default": 150},
                "region": {"type": "string"},
                "output": {
                    "type": "string",
                    "description": "Niri output name or 'all'; defaults to main monitor",
                },
                "wait_ms": {"type": "integer", "minimum": 0, "default": 0},
                "action": {"type": "string", "enum": ["click", "rawclick", "move", "key", "type"]},
                "x": {"type": "integer"},
                "y": {"type": "integer"},
                "button": {"type": "string", "enum": ["left", "right", "middle"], "default": "left"},
                "key": {"type": "integer"},
                "text": {"type": "string"},
                "window": {
                    "type": "string",
                    "description": "title substring of target window; focuses it if another window has focus",
                },
            },
            "additionalProperties": False,
        },
    },
]


class ToolError(Exception):
    pass


def log(msg):
    try:
        LOG_DIR.mkdir(parents=True, exist_ok=True)
        with (LOG_DIR / "screen-mcp.log").open("a") as f:
            f.write(f"{time.strftime('%H:%M:%S')} {msg}\n")
    except OSError:
        pass


def tool_path(name, fallback=None):
    found = shutil.which(name)
    if found:
        return found
    if fallback and Path(fallback).exists():
        return fallback
    raise ToolError(f"{name} is not on PATH")


def grim_path():
    return tool_path("grim", f"/etc/profiles/per-user/{os.environ.get('USER', '')}/bin/grim")


def ydotool_path():
    return tool_path("ydotool")


def ydotoold_path():
    return tool_path("ydotoold")


def tesseract_path():
    return tool_path("tesseract")


def out_path(tag="shot"):
    global SEQ
    SEQ += 1
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    return OUT_DIR / f"{tag}-{time.time_ns()}-{SEQ}.png"


def niri_json(*args):
    niri = shutil.which("niri")
    if not niri:
        return None
    try:
        res = subprocess.run(
            [niri, "msg", "--json", *args], capture_output=True, text=True, timeout=5
        )
        if res.returncode != 0 or not res.stdout.strip():
            return None
        return json.loads(res.stdout)
    except (OSError, subprocess.TimeoutExpired, json.JSONDecodeError):
        return None


def niri_windows():
    data = niri_json("windows")
    return data if isinstance(data, list) else []


def output_position(info):
    pos = info.get("logical") or info.get("logical_position") or {}
    if isinstance(pos, dict):
        return pos.get("x", 0), pos.get("y", 0)
    if isinstance(pos, (list, tuple)) and len(pos) >= 2:
        return pos[0], pos[1]
    return 0, 0


def main_output():
    global _MAIN_OUTPUT
    if _MAIN_OUTPUT:
        return _MAIN_OUTPUT
    outputs = niri_json("outputs")
    if not isinstance(outputs, dict) or not outputs:
        return None
    names = sorted(outputs)
    for name in names:
        x, y = output_position(outputs[name])
        if x == 0 and y == 0:
            _MAIN_OUTPUT = name
            return name
    _MAIN_OUTPUT = min(
        names,
        key=lambda n: (output_position(outputs[n])[1], output_position(outputs[n])[0]),
    )
    return _MAIN_OUTPUT


def resolve_output(output=None):
    pick = output if output is not None else DEFAULT_OUTPUT
    if pick:
        return None if pick.lower() == "all" else pick
    return main_output()


def capture_label(region=None, output=None):
    if region:
        return region
    out = resolve_output(output)
    return f"output {out}" if out else "full layout"


def capture(region=None, output=None, path=None, scale=None):
    dest = path or out_path()
    out = resolve_output(output)
    cmd = [grim_path()]
    if scale:
        cmd += ["-s", str(scale)]
    if region:
        cmd += ["-g", region]
    elif out:
        cmd += ["-o", out]
    cmd.append(str(dest))
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=15)
    if res.returncode != 0:
        raise ToolError(f"grim failed: {res.stderr.strip() or res.stdout.strip()}")
    return dest


def image_block(path):
    data = base64.b64encode(Path(path).read_bytes()).decode("ascii")
    return {"type": "image", "data": data, "mimeType": "image/png"}


def text_block(text):
    return {"type": "text", "text": text}


def focused_window():
    data = niri_json("focused-window")
    return data if isinstance(data, dict) else None


def window_text(win):
    if not win:
        return "focused window: (none)"
    title = win.get("title") or "(untitled)"
    app = win.get("app_id") or "?"
    return f'focused window: "{title}" ({app})'


def ensure_window(expected):
    win = focused_window()
    if not expected:
        return win, False
    matches = [
        w for w in niri_windows()
        if expected.lower() in (w.get("title") or "").lower()
    ]
    if not matches:
        raise ToolError(
            f'no window title matches "{expected}"; {window_text(win)}; refusing input'
        )
    if len(matches) > 1:
        # Floating windows include the side rail and chat panels whose titles can
        # contain the project name; prefer the single tiled match when there is one.
        tiled = [w for w in matches if not w.get("is_floating")]
        win_id = (win or {}).get("id")
        focused_match = [w for w in matches if w.get("id") == win_id]
        if len(tiled) == 1:
            matches = tiled
        elif focused_match:
            matches = focused_match
        else:
            titles = ", ".join(
                f'"{w.get("title") or "(untitled)"}"' for w in matches[:5]
            )
            raise ToolError(
                f'window "{expected}" matches several windows: {titles}; refusing input'
            )
    target = matches[0]
    if win and win.get("id") == target.get("id"):
        return win, False
    niri = shutil.which("niri")
    if not niri:
        raise ToolError(
            f'focused window does not match "{expected}" and niri is unavailable'
        )
    res = subprocess.run(
        [niri, "msg", "action", "focus-window", "--id", str(target.get("id"))],
        capture_output=True, text=True, timeout=5,
    )
    if res.returncode != 0:
        raise ToolError(
            f"niri focus-window failed: {res.stderr.strip() or res.stdout.strip()}"
        )
    deadline = time.monotonic() + 1.5
    while time.monotonic() < deadline:
        win = focused_window()
        if win and win.get("id") == target.get("id"):
            return win, True
        time.sleep(0.05)
    raise ToolError(
        f'could not focus window "{expected}"; {window_text(focused_window())}; '
        "refusing input"
    )


def ensure_daemon():
    running = subprocess.run(["pgrep", "-x", "ydotoold"], capture_output=True).returncode == 0
    if SOCK.exists() and running:
        return
    SOCK.parent.mkdir(parents=True, exist_ok=True)
    try:
        if SOCK.exists() and not running:
            SOCK.unlink()
    except OSError:
        pass
    subprocess.Popen(
        [ydotoold_path(), "--socket-path", str(SOCK), "--socket-perm", "0600"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True,
    )
    deadline = time.monotonic() + 3.0
    while time.monotonic() < deadline:
        if SOCK.exists():
            return
        time.sleep(0.05)
    raise ToolError("ydotoold did not create its socket")


def ydo(args, timeout=15):
    res = subprocess.run([ydotool_path(), *args], capture_output=True, text=True, timeout=timeout)
    if res.returncode != 0:
        raise ToolError(f"ydotool failed: {res.stderr.strip() or res.stdout.strip()}")


def button_code(button):
    codes = {"left": "0xC0", "right": "0xC1", "middle": "0xC2"}
    if button not in codes:
        raise ToolError(f"unknown button: {button}")
    return codes[button]


def move_to(x, y):
    for _ in range(10):
        ydo(["mousemove", "--", "-1000", "-1000"])
    time.sleep(0.15)
    ydo(["mousemove", "--", str(x), str(y)])


def do_action(action, args):
    ensure_daemon()
    button = args.get("button", "left")
    if action == "click":
        if "x" not in args or "y" not in args:
            raise ToolError("click needs x and y")
        move_to(int(args["x"]), int(args["y"]))
        time.sleep(0.25)
        ydo(["click", "-D", "100", button_code(button)])
    elif action == "rawclick":
        ydo(["click", "-D", "100", button_code(button)])
    elif action == "move":
        if "x" not in args or "y" not in args:
            raise ToolError("move needs x and y")
        move_to(int(args["x"]), int(args["y"]))
    elif action == "key":
        if "key" not in args:
            raise ToolError("key needs an evdev key code")
        code = int(args["key"])
        ydo(["key", "-d", "100", f"{code}:1", f"{code}:0"])
    elif action == "type":
        if "text" not in args:
            raise ToolError("type needs text")
        ydo(["type", "-d", "45", "-H", "35", str(args["text"])])
    else:
        raise ToolError(f"unknown action: {action}")


def action_summary(action, args):
    if action in ("click", "move"):
        return f"{action} {args.get('x')},{args.get('y')}"
    if action == "rawclick":
        return f"{action} {args.get('button', 'left')}"
    if action == "key":
        return f"key {args.get('key')}"
    if action == "type":
        return f"type {str(args.get('text'))[:40]!r}"
    return str(action)


def wait_for_change(region, output, baseline_path, timeout_ms, interval_ms, settle_ms):
    base = Path(baseline_path).read_bytes()
    tmp = OUT_DIR / f"poll-{uuid.uuid4().hex}.png"
    deadline = time.monotonic() + timeout_ms / 1000.0
    while True:
        capture(region, output, tmp)
        if tmp.read_bytes() != base:
            if settle_ms:
                time.sleep(settle_ms / 1000.0)
            try:
                tmp.unlink()
            except OSError:
                pass
            return True, capture(region, output)
        if time.monotonic() >= deadline:
            try:
                tmp.unlink()
            except OSError:
                pass
            return False, capture(region, output)
        time.sleep(max(0.02, interval_ms / 1000.0))


def tool_shot(args):
    region = args.get("region") or None
    output = args.get("output") or None
    label = capture_label(region, output)
    path = capture(region, output)
    win = focused_window()
    size = path.stat().st_size
    return {
        "content": [
            text_block(f"Captured {label} ({size} bytes): {path}\n{window_text(win)}"),
            image_block(path),
        ]
    }


def tool_act(args):
    t0 = time.monotonic()
    win, focused = ensure_window(args.get("window"))
    action = args.get("action")
    region = args.get("region") or None
    output = args.get("output") or None
    capture_after = args.get("capture", True)
    wait_change = bool(args.get("wait_change", False))
    baseline = capture(region, output, out_path("before")) if wait_change and capture_after else None
    do_action(action, args)
    if wait_change and capture_after:
        changed, frame = wait_for_change(
            region, output, baseline, int(args.get("timeout_ms", 3000)),
            int(args.get("interval_ms", 80)), int(args.get("settle_ms", 100)),
        )
    else:
        time.sleep(max(0, int(args.get("wait_ms", 250))) / 1000.0)
        changed = False
        frame = capture(region, output) if capture_after else None
    elapsed = (time.monotonic() - t0) * 1000
    head = f"{action_summary(action, args)}: {elapsed:.0f} ms\n{window_text(win)}"
    if focused:
        head += "\nfocused matching window"
    if wait_change and capture_after:
        head += f"\nchanged={changed}"
    if capture_after:
        head += f"\ncapture: {capture_label(region, output)}"
    blocks = [text_block(head)]
    if frame:
        blocks.append(image_block(frame))
    return {"content": blocks}


def tool_wait_text(args, t0):
    pattern = args.get("pattern")
    if not pattern:
        raise ToolError("text wait needs pattern")
    region = args.get("region") or None
    output = args.get("output") or None
    timeout = float(args.get("timeout_s", 10))
    interval = max(0.05, int(args.get("interval_ms", 250)) / 1000.0)
    try:
        rx = re.compile(pattern, re.I)
    except re.error as e:
        raise ToolError(f"bad regex: {e}")
    tesseract = tesseract_path()
    frame = OUT_DIR / "ocr-poll.png"
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    deadline = time.monotonic() + timeout
    last_text = ""
    while True:
        try:
            capture(region, output, frame, scale=2)
            res = subprocess.run(
                [tesseract, str(frame), "stdout", "--psm", "6"],
                capture_output=True, text=True, timeout=10,
            )
            last_text = res.stdout or ""
            if rx.search(last_text):
                final = capture(region, output)
                matched = [ln for ln in last_text.splitlines() if rx.search(ln)][:8]
                elapsed = (time.monotonic() - t0) * 1000
                body = f"OCR matched /{pattern}/ in {elapsed:.0f} ms\n" + "\n".join(matched)
                return {"content": [text_block(body), image_block(final)]}
        except (ToolError, subprocess.TimeoutExpired):
            pass
        if time.monotonic() >= deadline:
            break
        time.sleep(min(interval, max(0.0, deadline - time.monotonic())))
    elapsed = (time.monotonic() - t0) * 1000
    tail = "\n".join(last_text.splitlines()[-12:])
    blocks = [text_block(f"OCR timed out after {elapsed:.0f} ms for /{pattern}/\n{tail}")]
    try:
        blocks.append(image_block(capture(region, output)))
    except ToolError:
        pass
    return {"content": blocks}


def tool_wait_change(args, t0):
    region = args.get("region") or None
    output = args.get("output") or None
    baseline = capture(region, output, out_path("before"))
    changed, frame = wait_for_change(
        region, output, baseline, int(float(args.get("timeout_s", 10)) * 1000),
        int(args.get("interval_ms", 150)), int(args.get("settle_ms", 100)),
    )
    elapsed = (time.monotonic() - t0) * 1000
    note = "changed" if changed else "timed out"
    what = capture_label(region, output)
    return {
        "content": [
            text_block(f"screen {note} in {elapsed:.0f} ms ({what})"),
            image_block(frame),
        ]
    }


def tool_wait(args):
    t0 = time.monotonic()
    mode = args.get("mode")
    if mode == "text":
        return tool_wait_text(args, t0)
    if mode == "change":
        return tool_wait_change(args, t0)
    raise ToolError(f"unknown wait mode: {mode}")


def tool_burst(args):
    t0 = time.monotonic()
    action = args.get("action")
    win, focused = ensure_window(args.get("window"))
    if action:
        do_action(action, args)
    region = args.get("region") or None
    output = args.get("output") or None
    pre_wait = int(args.get("wait_ms", 0))
    if pre_wait:
        time.sleep(pre_wait / 1000.0)
    count = max(1, min(8, int(args.get("count", 4))))
    interval_ms = max(30, int(args.get("interval_ms", 150)))
    head = window_text(win) if win else ""
    if focused:
        head += ("\n" if head else "") + "focused matching window"
    blocks = [text_block(head)] if head else []
    start = time.monotonic()
    for i in range(count):
        target = start + i * interval_ms / 1000.0
        delay = target - time.monotonic()
        if delay > 0:
            time.sleep(delay)
        path = capture(region, output)
        blocks.append(text_block(f"frame {i + 1}/{count} at +{(time.monotonic() - t0) * 1000:.0f} ms"))
        blocks.append(image_block(path))
    return {"content": blocks}


def call_tool(name, args):
    args = args or {}
    t0 = time.monotonic()
    log(f"call {name} {json.dumps(args)[:200]}")
    if name == "shot":
        result = tool_shot(args)
    elif name == "act":
        result = tool_act(args)
    elif name == "wait":
        result = tool_wait(args)
    elif name == "burst":
        result = tool_burst(args)
    else:
        raise ToolError(f"unknown tool: {name}")
    log(f"done {name} {((time.monotonic() - t0) * 1000):.0f} ms")
    return result


def handle_message(msg):
    method = msg.get("method")
    mid = msg.get("id")
    params = msg.get("params") or {}
    if method == "initialize":
        version = params.get("protocolVersion") or "2025-11-25"
        return {
            "jsonrpc": "2.0",
            "id": mid,
            "result": {
                "protocolVersion": version,
                "capabilities": {"tools": {"listChanged": False}},
                "serverInfo": {"name": "screen", "version": "1.0.0"},
                "instructions": (
                    "Desktop screen tools for Niri/Wayland. Tools return PNG images directly. "
                    "Captures default to the main output at logical 0,0; pass output='all' for "
                    "every monitor. Prefer small region crops. act sends real mouse/keyboard "
                    "input; pass window as a title substring to focus and target a matching "
                    "window, and only act when the user says the desktop is free."
                ),
            },
        }
    if method == "tools/list":
        return {"jsonrpc": "2.0", "id": mid, "result": {"tools": TOOLS}}
    if method == "tools/call":
        name = params.get("name")
        try:
            result = call_tool(name, params.get("arguments") or {})
        except ToolError as e:
            result = {"content": [text_block(f"error: {e}")], "isError": True}
        except subprocess.TimeoutExpired as e:
            result = {"content": [text_block(f"error: timed out waiting for {e.cmd}")], "isError": True}
        except Exception as e:
            log(f"error {name}: {type(e).__name__}: {e}")
            result = {"content": [text_block(f"error: {type(e).__name__}: {e}")], "isError": True}
        return {"jsonrpc": "2.0", "id": mid, "result": result}
    if method == "ping":
        return {"jsonrpc": "2.0", "id": mid, "result": {}}
    if mid is None:
        return None
    return {"jsonrpc": "2.0", "id": mid, "error": {"code": -32601, "message": f"method not found: {method}"}}


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log("start")
    for raw in sys.stdin:
        raw = raw.strip()
        if not raw:
            continue
        try:
            msg = json.loads(raw)
        except json.JSONDecodeError as e:
            log(f"bad json: {e}")
            continue
        try:
            reply = handle_message(msg)
        except Exception as e:
            log(f"fatal handler error: {type(e).__name__}: {e}")
            reply = {
                "jsonrpc": "2.0",
                "id": msg.get("id"),
                "error": {"code": -32603, "message": str(e)},
            }
        if reply is not None:
            sys.stdout.write(json.dumps(reply, separators=(",", ":")) + "\n")
            sys.stdout.flush()
    log("eof")


if __name__ == "__main__":
    main()
