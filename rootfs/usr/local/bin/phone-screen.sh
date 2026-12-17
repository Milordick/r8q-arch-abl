#!/usr/bin/env bash
set -euo pipefail

FLAG="$HOME/.config/hypr/custom/auto-disable-dsi"
CMD="${1:-toggle}"

has_ext() {
    hyprctl monitors -j | python3 -c 'import sys,json; ms=json.load(sys.stdin); sys.exit(0 if any(m["name"] not in ("DSI-1","FALLBACK") and not m["name"].startswith("HEADLESS") and not m.get("disabled") and m.get("width",0)>0 for m in ms) else 1)'
}

dsi_active() {
    hyprctl monitors -j | python3 -c 'import sys,json; ms=json.load(sys.stdin); sys.exit(0 if any(m["name"]=="DSI-1" and not m.get("disabled") for m in ms) else 1)'
}

clear_dsi_special() {
    local sp
    sp=$(hyprctl monitors -j | python3 -c 'import sys,json; ms=json.load(sys.stdin); print(next((m.get("specialWorkspace",{}).get("name","") for m in ms if m.get("name")=="DSI-1"), ""))' 2>/dev/null || true)
    if [[ "$sp" == special:* ]]; then
        hyprctl dispatch togglespecialworkspace "${sp#special:}" >/dev/null 2>&1 || true
    fi
}

ensure_dsi_brightness() {
    local b="/sys/class/backlight/ae94000.dsi.0/brightness"
    if [[ -r "$b" ]]; then
        local cur
        cur=$(cat "$b" 2>/dev/null || echo 0)
        if [[ "$cur" -lt 25 ]]; then
            brightnessctl -d ae94000.dsi.0 set 450 >/dev/null 2>&1 || true
        fi
    fi
}

case "$CMD" in
    off)
        if ! has_ext; then
            echo "Refusing to disable DSI-1: no real external monitor active" >&2
            exit 1
        fi
        hyprctl eval "hl.config({ input = { touchdevice = { enabled = false } } })" >/dev/null
        sleep 0.08
        hyprctl eval "hl.monitor({ output = 'DSI-1', disabled = true })" >/dev/null
        ;;
    on)
        hyprctl eval "hl.monitor({ output = 'DSI-1', disabled = false, mode = '1080x2400@120', position = '0x0', scale = 2.4, transform = 0 })" >/dev/null
        sleep 0.15
        hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })' >/dev/null 2>&1 || true
        ensure_dsi_brightness
        hyprctl eval "hl.config({ input = { touchdevice = { enabled = true, output = 'DSI-1', transform = 0 } } })" >/dev/null
        clear_dsi_special
        ;;
    toggle)
        if dsi_active; then "$0" off; else "$0" on; fi
        ;;
    auto-on)
        touch "$FLAG"
        if has_ext; then "$0" off; fi
        ;;
    auto-off)
        rm -f "$FLAG"
        "$0" on
        ;;
    *)
        echo "Usage: $0 {off|on|toggle|auto-on|auto-off}" >&2
        exit 2
        ;;
esac
