-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in          = 4,
        gaps_out         = 10,
        border_size      = 0,
        resize_on_border = true,
        allow_tearing    = true,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
    },

    decoration = {
        rounding         = 25,
        rounding_power   = 1.0,
        active_opacity   = 0.9,
        inactive_opacity = 0.9,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "0xee1a1a1a",
        },

        blur = {
            enabled           = true,
            size              = 10,
            passes            = 1,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = true,
            vibrancy          = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Curves & Springs
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 }    } })
hl.curve("silk",         { type = "bezier", points = { { 0.16, 1 },    { 0.3, 1 }     } })
hl.curve("overshot",     { type = "bezier", points = { { 0.05, 0.9 },  { 0.1, 1.04 }  } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 }    } })
hl.curve("quick",        { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 }     } })
hl.curve("linear",       { type = "bezier", points = { { 0, 0 },       { 1, 1 }       } })
hl.curve("easy",         { type = "spring", mass = 0.9, stiffness = 260, dampening = 23 })

-- Animations (Fluid springs, silk exits, depth-faded workspaces & scratchpads)
hl.animation({ leaf = "global",              enabled = true,  speed = 10,   bezier = "silk" })
hl.animation({ leaf = "border",              enabled = true,  speed = 5.0,  bezier = "easeOutQuint" })
hl.animation({ leaf = "borderangle",         enabled = true,  speed = 35,   bezier = "linear",       style = "loop" })
hl.animation({ leaf = "windows",             enabled = true,  speed = 4.6,  spring = "easy" })
hl.animation({ leaf = "windowsIn",           enabled = true,  speed = 4.2,  bezier = "overshot",     style = "popin 84%" })
hl.animation({ leaf = "windowsOut",          enabled = true,  speed = 2.6,  bezier = "silk",         style = "popin 86%" })
hl.animation({ leaf = "windowsMove",         enabled = true,  speed = 4.2,  spring = "easy" })
hl.animation({ leaf = "fadeIn",              enabled = true,  speed = 2.4,  bezier = "silk" })
hl.animation({ leaf = "fadeOut",             enabled = true,  speed = 2.0,  bezier = "silk" })
hl.animation({ leaf = "fade",                enabled = true,  speed = 3.2,  bezier = "quick" })
hl.animation({ leaf = "fadeSwitch",          enabled = true,  speed = 2.8,  bezier = "silk" })
hl.animation({ leaf = "fadeShadow",          enabled = true,  speed = 2.8,  bezier = "silk" })
hl.animation({ leaf = "layers",              enabled = true,  speed = 3.6,  bezier = "silk" })
hl.animation({ leaf = "layersIn",            enabled = true,  speed = 2.6,  bezier = "overshot",     style = "popin 90%" })
hl.animation({ leaf = "layersOut",           enabled = true,  speed = 2.8,  bezier = "silk",         style = "popin 92%" })
hl.animation({ leaf = "fadeLayersIn",        enabled = true,  speed = 2.4,  bezier = "silk" })
hl.animation({ leaf = "fadeLayersOut",       enabled = true,  speed = 2.0,  bezier = "silk" })
hl.animation({ leaf = "workspaces",          enabled = true,  speed = 4.5,  bezier = "silk",         style = "slidefade 15%" })
hl.animation({ leaf = "workspacesIn",        enabled = true,  speed = 4.5,  bezier = "silk",         style = "slidefade 15%" })
hl.animation({ leaf = "workspacesOut",       enabled = true,  speed = 4.5,  bezier = "silk",         style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace",    enabled = true,  speed = 4.2,  bezier = "overshot",     style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true,  speed = 4.2,  bezier = "overshot",     style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true,  speed = 3.4,  bezier = "silk",         style = "slidefadevert 15%" })
hl.animation({ leaf = "zoomFactor",          enabled = true,  speed = 6.5,  bezier = "silk" })

-- Layer Rules (Smooth animated Rofi popups + crisp translucent bar/notifications)
hl.layer_rule({ match = { namespace = "rofi" },          blur = true, ignore_alpha = 0.2, animation = "popin 88%" })
hl.layer_rule({ match = { namespace = "waybar.*" },        blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true, ignore_alpha = 0.2, animation = "slide right" })
