-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- 1. Export Wayland & Qt environment to systemd/D-Bus first
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME=qt6ct QT_STYLE_OVERRIDE=kvantum GTK_THEME=Adwaita:dark")

    -- 2. Core UI, Wallpaper & Color Sync (sequential so colors sync after wallpaper loads)
    hl.exec_cmd("bash -c '/home/xander/.local/bin/wallpaper-restore && /home/xander/.local/bin/rmpc-sync'")
    hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")
    hl.exec_cmd("pgrep -f 'waybar.*[l]yrics.jsonc' >/dev/null || waybar -c /home/xander/.config/waybar/lyrics.jsonc -s /home/xander/.config/waybar/lyrics.css")
    hl.exec_cmd("pgrep -x dunst >/dev/null || dunst")
    hl.exec_cmd("pgrep -f '[u]i-sfx' >/dev/null || /home/xander/.local/bin/ui-sfx")
    hl.exec_cmd("pgrep -x cava-bg >/dev/null || VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json cava-bg")
    hl.exec_cmd("pgrep -f '[c]ava-bg-watchdog' >/dev/null || nohup /home/xander/.local/bin/cava-bg-watchdog >/dev/null 2>&1 &")

    -- 3. Power, Night Light & Compositor Helpers
    hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")
    hl.exec_cmd("pgrep -x hyprsunset >/dev/null || hyprsunset")
    hl.exec_cmd("pgrep -f '/usr/bin/[p]ypr' >/dev/null || pypr")
    hl.exec_cmd("pgrep -f '[i]nfinite-desktop-daemon' >/dev/null || /home/xander/.local/bin/infinite-desktop-daemon")

    -- 4. Clipboard History (Capped at 25 items)
    hl.exec_cmd("pgrep -f 'wl-paste --type text' >/dev/null || wl-paste --type text --watch cliphist -max-items 25 store")
    hl.exec_cmd("pgrep -f 'wl-paste --type image' >/dev/null || wl-paste --type image --watch cliphist -max-items 25 store")
    hl.exec_cmd("pgrep -x udiskie >/dev/null || udiskie -t")
    hl.exec_cmd("xrdb -merge ~/.Xresources && xsetroot -cursor_name left_ptr")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
