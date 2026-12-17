#!/usr/bin/env python3
import json
import os
import socket
import subprocess
import time
from pathlib import Path

RUNTIME = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
SIG = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
if not SIG:
    hypr_dir = Path(RUNTIME) / "hypr"
    if hypr_dir.exists():
        sigs = sorted(hypr_dir.iterdir(), key=lambda p: p.stat().st_mtime, reverse=True)
        if sigs:
            SIG = sigs[0].name
if not SIG:
    raise SystemExit("No HYPRLAND_INSTANCE_SIGNATURE")

SOCK2 = f"{RUNTIME}/hypr/{SIG}/.socket2.sock"
ENV = dict(
    os.environ,
    XDG_RUNTIME_DIR=RUNTIME,
    HYPRLAND_INSTANCE_SIGNATURE=SIG,
    WAYLAND_DISPLAY=os.environ.get("WAYLAND_DISPLAY", "wayland-1"),
    QT_QPA_PLATFORM="wayland",
)

def hyprctl(*args):
    return subprocess.run(["hyprctl", *args], env=ENV, capture_output=True, text=True)

def external_monitors():
    res = hyprctl("monitors", "-j")
    try:
        mons = json.loads(res.stdout)
    except Exception:
        return []
    return [m["name"] for m in mons if m.get("name") and m["name"] != "DSI-1"]

def is_dp_qs_running():
    return subprocess.run(["pgrep", "-f", "qs -c dp-monitor"], capture_output=True).returncode == 0

def sync_monitors():
    exts = external_monitors()
    if exts:
        for name in exts:
            hyprctl("keyword", "monitor", f"{name},preferred,auto,1")
        if not is_dp_qs_running():
            subprocess.Popen(
                ["qs", "-c", "dp-monitor"],
                env=ENV,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )
    else:
        subprocess.run(["pkill", "-f", "qs -c dp-monitor"], capture_output=True)

sync_monitors()

while True:
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.connect(SOCK2)
            buf = b""
            while True:
                chunk = s.recv(4096)
                if not chunk:
                    break
                buf += chunk
                while b"\n" in buf:
                    line, buf = buf.split(b"\n", 1)
                    ev = line.decode(errors="ignore")
                    if ev.startswith(("monitoradded>>", "monitorremoved>>")):
                        time.sleep(0.3)
                        sync_monitors()
    except Exception:
        time.sleep(2)
