--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Prevent apps from forcing maximize on their own
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix XWayland empty drag tooltips stealing focus
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Floating & centered utility dialogs with clean default size
hl.window_rule({
    name   = "floating-dialogs",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|xdg-desktop-portal-gtk|hyprland-run|blueman-manager|nm-connection-editor)$" },
    float  = true,
    center = true,
    size   = "850 560",
})

-- Picture-in-Picture video windows: float, pin across workspaces, 100% opaque
hl.window_rule({
    name    = "pip-floating",
    match   = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float   = true,
    pin     = true,
    opacity = "1.0 1.0",
})

-- Subtle glass opacity for Dolphin
hl.window_rule({
    name    = "dolphin-glass",
    match   = { class = "^(org\\.kde\\.dolphin)$" },
    opacity = "0.94 0.90",
})

-- Gaming: lowest latency (tearing), 100% opaque, zero blur/shadow overhead, keep screen awake
hl.window_rule({
    name         = "gaming-fullscreen",
    match        = { fullscreen = true },
    opacity      = "1.0 1.0",
    no_blur      = true,
    no_shadow    = true,
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    name         = "gaming-clients",
    match        = { class = "^(steam_app_.*|gamescope|tf_linux64|org\\.vinegarhq\\.Sober|ZenlessZoneZero.*)$" },
    opacity      = "1.0 1.0",
    no_blur      = true,
    no_shadow    = true,
    idle_inhibit = "focus",
})

-- Floating drag-and-drop card for yazi (Ctrl+D)
hl.window_rule({
    name   = "ripdrag-float",
    match  = { class = "^(ripdrag)$" },
    float  = true,
    pin    = true,
    center = true,
})

-- Frosted glass blur for Quickshell media + equalizer popup
hl.layer_rule({
    name         = "quickshell-blur",
    match        = { namespace = "^quickshell$" },
    blur         = true,
    ignore_alpha = 0,
})
