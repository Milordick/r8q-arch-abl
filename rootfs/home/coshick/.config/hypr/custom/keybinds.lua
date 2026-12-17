hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"})
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("/home/alarm/.local/bin/power-button.sh"), { locked = true, release = true, description = "Lock and toggle screen power" })
hl.bind("SUPER + R", hl.dsp.exec_cmd("/home/alarm/.local/bin/rotate-screen.sh"), { description = "Rotate screen" })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("/home/alarm/.local/bin/vol-or-bright.sh up"), { locked = true, description = "Volume or brightness up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("/home/alarm/.local/bin/vol-or-bright.sh down"), { locked = true, description = "Volume or brightness down" })
hl.bind("SUPER + D", hl.dsp.exec_cmd("fuzzel"), { description = "App launcher" })

hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("/home/alarm/.config/hypr/custom/scripts/phone-screen.sh toggle"), { description = "Display: Toggle phone screen (DSI-1)" })
