#!/usr/bin/env bash
# r8q volume keys: adjust audio sink when one exists, otherwise DSI brightness.
set -u
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
cmd="${1:-}"
if wpctl get-volume @DEFAULT_AUDIO_SINK@ >/dev/null 2>&1; then
    case "$cmd" in
        up)   wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ ;;
        down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
        *) exit 2 ;;
    esac
else
    case "$cmd" in
        up)   brightnessctl -d ae94000.dsi.0 set 10%+ ;;
        down) brightnessctl -d ae94000.dsi.0 set 10%- ;;
        *) exit 2 ;;
    esac
fi
