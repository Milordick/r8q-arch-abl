#!/usr/bin/env bash
export PATH=/usr/local/bin:/usr/bin:/bin
export XDG_RUNTIME_DIR=/run/user/1000
export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/1000/hypr/ 2>/dev/null | head -n1)
CUR=$(hyprctl monitors -j | jq -r ".[] | select(.name==\"DSI-1\") | .transform")
if [ "$CUR" = "0" ]; then
  SCALE=2.0; TRANSFORM=1
else
  SCALE=2.4; TRANSFORM=0
fi
cat > /home/alarm/.config/hypr/custom/general.lua <<LUA
hl.monitor({
    output = "DSI-1",
    mode = "1080x2400@120",
    position = "0x0",
    scale = ${SCALE},
    transform = ${TRANSFORM}
})
hl.config({
    input = {
        touchdevice = {
            output = "DSI-1",
            transform = ${TRANSFORM}
        }
    }
})
LUA
hyprctl reload
