-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- 1. Export Wayland & Qt environment to systemd/D-Bus first
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME=qt6ct QT_STYLE_OVERRIDE=kvantum GTK_THEME=Adwaita:dark")

    -- 2. Core UI, Wallpaper & Color Sync (sequential so colors sync after wallpaper loads)
    hl.exec_cmd("bash -c '/home/xander/.local/bin/wallpaper-restore && /home/xander/.local/bin/rmpc-sync'")
    hl.exec_cmd("waybar")
    hl.exec_cmd("waybar -c /home/xander/.config/waybar/lyrics.jsonc -s /home/xander/.config/waybar/lyrics.css")
    hl.exec_cmd("pgrep -x dunst >/dev/null || dunst")
    hl.exec_cmd("pgrep -f '[u]i-sfx' >/dev/null || /home/xander/.local/bin/ui-sfx")
    hl.exec_cmd("bash -c 'sleep 1.5; rm -f ~/.config/cava-bg/daemon.pid; pgrep -x cava-bg >/dev/null || nohup cava-bg >/dev/null 2>&1 &'")

    -- 3. Power, Night Light & Compositor Helpers
    hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")
    hl.exec_cmd("pgrep -x hyprsunset >/dev/null || hyprsunset")
    hl.exec_cmd("pgrep -f '/usr/bin/[p]ypr' >/dev/null || pypr")
    hl.exec_cmd("pgrep -f 'infinite_desktop_core.py' >/dev/null || python3 /home/xander/.local/bin/infinite-v2/infinite_desktop_core.py 1.6 > /tmp/infinite-desktop.log 2>&1")

    -- 4. Clipboard History (Capped at 25 items)
    hl.exec_cmd("wl-paste --type text --watch cliphist -max-items 25 store")
    hl.exec_cmd("wl-paste --type image --watch cliphist -max-items 25 store")
end)
