#!/bin/sh
# r8q Hyprland session bootstrap (run by exec-once from hyprland.conf).
set -e

# Wait for the Wayland compositor socket to be usable.
i=0
while [ ! -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ] && [ $i -lt 50 ]; do
    sleep 0.1
    i=$((i + 1))
done

# Audio: pipewire stack runs as user units.
for u in pipewire.socket pipewire-pulse.socket wireplumber.service; do
    systemctl --user start "$u" 2>/dev/null || true
done

# Notifications.
if command -v mako >/dev/null 2>&1; then
    pgrep -x mako >/dev/null 2>&1 || mako >/dev/null 2>&1 &
fi

# Wallpaper: solid dark backdrop generated once, cheap on Freedreno.
WP="$HOME/.config/hypr/wallpaper.png"
if [ ! -f "$WP" ] && command -v convert >/dev/null 2>&1; then
    convert -size 1080x2400 xc:'#101418' "$WP" 2>/dev/null || true
fi
if [ -f "$WP" ] && command -v hyprpaper >/dev/null 2>&1; then
    pgrep -x hyprpaper >/dev/null 2>&1 || hyprpaper >/dev/null 2>&1 &
fi

# Phone-friendly: keep the panel at 60 Hz and blank gracefully.
hyprctl keyword monitor DSI-1,1080x2400@60,0x0,2.4 >/dev/null 2>&1 || true

exit 0
