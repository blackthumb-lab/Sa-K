------------------
---- MONITORS ----
------------------

-- Primary laptop panel (auto-detected: eDP-1)
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = "1",
    vrr      = 1,
})

-- Auto-configure any external HDMI/DP monitor plugged in later
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})
