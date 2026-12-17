# r8q: bring up Hyprland on tty1 once the msm display is ready
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    export XDG_RUNTIME_DIR="/run/user/$(id -u)"
    KMS=""
    i=0
    while [ $i -lt 120 ]; do
        for s in /sys/class/drm/card*-DSI-1/status; do
            [ -r "$s" ] || continue
            if [ "$(cat "$s")" = "connected" ]; then
                KMS="/dev/dri/$(basename "$(dirname "$s")" | cut -d- -f1)"
                break
            fi
        done
        [ -n "$KMS" ] && break
        sleep 0.5; i=$((i + 1))
    done
    [ -n "$KMS" ] && export AQ_DRM_DEVICES="$KMS:/dev/dri/renderD128"
    sleep 4
    /usr/bin/start-hyprland > "$HOME/hyprland.log" 2>&1 &
    wait
fi

# opencode

# r8q: shared user PATH
[ -r /etc/profile.d/20-user-local-path.sh ] && . /etc/profile.d/20-user-local-path.sh
