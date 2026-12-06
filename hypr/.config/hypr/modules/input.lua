---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "us",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",

        repeat_rate  = 35,
        repeat_delay = 250,

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Raw 1:1 tracking (no pointer acceleration) for 2.4G wireless mouse
hl.device({
    name          = "compx-2.4g-receiver-mouse",
    sensitivity   = -0.4,
    accel_profile = "flat",
})
