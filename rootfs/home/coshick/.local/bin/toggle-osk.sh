#!/bin/bash
export XDG_RUNTIME_DIR=/run/user/1000
export WAYLAND_DISPLAY=$(ls "$XDG_RUNTIME_DIR" 2>/dev/null | grep -m1 "^wayland-[0-9]$")
if pgrep -x wvkbd-mobintl >/dev/null; then
    pkill -x wvkbd-mobintl
else
    nohup /usr/local/bin/wvkbd-mobintl -L 220 --bg 1c1b1f --fg 313033 --fg-sp 49454f --text e6e1e5 >/dev/null 2>&1 &
fi
