hl.monitor({
    output = "DSI-1",
    mode = "1080x2400@120",
    position = "0x0",
    scale = 2.4,
    transform = 0
})
hl.monitor({
    output = "DP-1",
    mode = "1920x1080@144",
    position = "auto",
    scale = 1
})

hl.config({
    input = {
        -- Same libinput pointer speed as host PC (KDE kcminputrc PointerAcceleration=-0.850)
        sensitivity = -0.850,
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        touchdevice = {
            output = "DSI-1",
            transform = 0
        }
    }
})
