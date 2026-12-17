#!/usr/bin/env bash
# r8q power key: short press locks session and toggles display DPMS.
set -u
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    sig=$(ls -1t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -n1 || true)
    [ -n "$sig" ] && export HYPRLAND_INSTANCE_SIGNATURE="$sig"
fi
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
    export WAYLAND_DISPLAY=wayland-1
fi
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
fi

screen_on() {
    hyprctl monitors all -j 2>/dev/null | python3 -c '
import json, sys
try:
    ms = json.load(sys.stdin)
except Exception:
    print(1); raise SystemExit
vals = [bool(m.get("dpmsStatus", True)) for m in ms if not m.get("disabled")]
print(1 if any(vals) else 0)
' 2>/dev/null || echo 1
}

lock_screen() {
    if command -v qs >/dev/null 2>&1 && qs -c ii ipc call lock activate >/dev/null 2>&1; then
        return 0
    fi
    hyprctl dispatch 'hl.dsp.global("quickshell:lock")' >/dev/null 2>&1 || true
}

if [ "$(screen_on)" = "1" ]; then
    lock_screen
    sleep 0.4
    hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })' >/dev/null 2>&1 || \
        hyprctl dispatch 'hl.dsp.dpms("off")' >/dev/null 2>&1 || true
else
    hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })' >/dev/null 2>&1 || \
        hyprctl dispatch 'hl.dsp.dpms("on")' >/dev/null 2>&1 || true
    sleep 0.4
    hyprctl dispatch 'hl.dsp.global("quickshell:lockFocus")' >/dev/null 2>&1 || true
fi
