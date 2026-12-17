#!/bin/sh
# Keep Adreno 650 at its stock 587 MHz ceiling so Freedreno/Hyprland/Electron
# frame pacing does not suffer from simple_ondemand ramp-up micro-stutter.
[ -d /sys/class/devfreq/3d00000.gpu ] || exit 0
echo 587000000 > /sys/class/devfreq/3d00000.gpu/min_freq 2>/dev/null || true
cat /sys/class/devfreq/3d00000.gpu/min_freq 2>/dev/null || true
# Ensure runtime PM stays allowed on GPU/GMU (required by a6xx_recover).
for d in /sys/bus/platform/devices/3d00000.gpu /sys/bus/platform/devices/3d6a000.gmu; do
    [ -e "$d/power/control" ] && echo auto > "$d/power/control" 2>/dev/null || true
done
