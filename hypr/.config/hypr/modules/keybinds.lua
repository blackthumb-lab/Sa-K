---------------------
---- MY PROGRAMS ----
---------------------

local mainMod     = "SUPER"

local bin         = "/home/xander/.local/bin/"
local inf         = "/home/xander/.local/bin/infinite-v2/"
local terminal    = "kitty"
local fileManager = "kitty -e yazi"

---------------------
---- KEYBINDINGS ----
---------------------

-- Core Apps & Menus
hl.bind(mainMod .. " + Q",         hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",         hl.dsp.window.close())
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + space",     hl.dsp.exec_cmd(bin .. "rofi-tui-menu"))
hl.bind(mainMod .. " + grave",     hl.dsp.exec_cmd("pypr toggle term"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("pypr toggle music"))
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("pypr toggle ai"))
hl.bind(mainMod .. " + slash",     hl.dsp.exec_cmd(bin .. "rofi-keybinds"))
hl.bind(mainMod .. " + K",         hl.dsp.exec_cmd(bin .. "rofi-commands"))
hl.bind(mainMod .. " + H",         hl.dsp.exec_cmd(bin .. "rofi-hub"))
hl.bind(mainMod .. " + Tab",       hl.dsp.exec_cmd("python3 " .. inf .. "canvas_gather_toggle.py"))
hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(bin .. "rofi-clipboard"))
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd(bin .. "rofi-wallpaper"))
hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd(bin .. "ascii-wallpaper"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(bin .. "wall-shuffle"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(bin .. "rofi-audio-out"))
hl.bind(mainMod .. " + G",         hl.dsp.exec_cmd(bin .. "gamemode-toggle"))
hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd(bin .. "layout-cycle"))
hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd("/home/xander/.config/waybar/launch.sh"))
hl.bind(mainMod .. " + X",         hl.dsp.exec_cmd(bin .. "rofi-power"))
hl.bind(mainMod .. " + M",         hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"))
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd(bin .. "nightlight-toggle"))
hl.bind(mainMod .. " + P",         hl.dsp.exec_cmd(bin .. "color-picker"))


-- Music Cockpit (rmpc + CRT Oscilloscope + Synced Lyrics)
hl.bind(mainMod .. " + ALT + M", hl.dsp.exec_cmd(bin .. "music-cockpit"))
hl.bind(mainMod .. " + Left",  hl.dsp.exec_cmd("mpc prev"))
hl.bind(mainMod .. " + Right", hl.dsp.exec_cmd("mpc next"))


-- Hyprtasking Directional Navigation & Window Moving
hl.bind(mainMod .. " + CTRL + H", function() hl.plugin.hyprtasking.move("left") end)
hl.bind(mainMod .. " + CTRL + L", function() hl.plugin.hyprtasking.move("right") end)
hl.bind(mainMod .. " + CTRL + K", function() hl.plugin.hyprtasking.move("up") end)
hl.bind(mainMod .. " + CTRL + J", function() hl.plugin.hyprtasking.move("down") end)

hl.bind(mainMod .. " + CTRL + SHIFT + H", function() hl.plugin.hyprtasking.movewindow("left") end)
hl.bind(mainMod .. " + CTRL + SHIFT + L", function() hl.plugin.hyprtasking.movewindow("right") end)
hl.bind(mainMod .. " + CTRL + SHIFT + K", function() hl.plugin.hyprtasking.movewindow("up") end)
hl.bind(mainMod .. " + CTRL + SHIFT + J", function() hl.plugin.hyprtasking.movewindow("down") end)

hl.bind(mainMod .. " + CTRL + Left",  function() hl.plugin.hyprtasking.move("left") end)
hl.bind(mainMod .. " + CTRL + Right", function() hl.plugin.hyprtasking.move("right") end)
hl.bind(mainMod .. " + CTRL + Up",    function() hl.plugin.hyprtasking.move("up") end)
hl.bind(mainMod .. " + CTRL + Down",  function() hl.plugin.hyprtasking.move("down") end)

hl.bind(mainMod .. " + CTRL + SHIFT + Left",  function() hl.plugin.hyprtasking.movewindow("left") end)
hl.bind(mainMod .. " + CTRL + SHIFT + Right", function() hl.plugin.hyprtasking.movewindow("right") end)
hl.bind(mainMod .. " + CTRL + SHIFT + Up",    function() hl.plugin.hyprtasking.movewindow("up") end)
hl.bind(mainMod .. " + CTRL + SHIFT + Down",  function() hl.plugin.hyprtasking.movewindow("down") end)

-- Spatial 2D Canvas Overview (Super + Z)
hl.bind(mainMod .. " + Z", function()
    if hl.plugin and hl.plugin.hyprtasking then
        hl.plugin.hyprtasking.toggle("cursor")
    end
end)
hl.bind("Escape", function()
    if hl.plugin and hl.plugin.hyprtasking and hl.plugin.hyprtasking.is_active() then
        hl.plugin.hyprtasking.toggle("cursor")
    end
end, { non_consuming = true })

-- Infinite Desktop v2 (Super+Shift+D toggle, Super+Alt+Mouse pan, Super+Arrows navigate)
hl.bind(mainMod .. " + SHIFT + D",     hl.dsp.exec_cmd("python3 " .. inf .. "floating_tile_toggle.py"))
hl.bind(mainMod .. " + left",          hl.dsp.exec_cmd("python3 " .. inf .. "navigate_windows.py left"))
hl.bind(mainMod .. " + right",         hl.dsp.exec_cmd("python3 " .. inf .. "navigate_windows.py right"))
hl.bind(mainMod .. " + up",            hl.dsp.exec_cmd("python3 " .. inf .. "navigate_windows.py up"))
hl.bind(mainMod .. " + down",          hl.dsp.exec_cmd("python3 " .. inf .. "navigate_windows.py down"))
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py left"),   { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py right"),  { repeating = true })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py up"),     { repeating = true })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py down"),   { repeating = true })
hl.bind(mainMod .. " + CTRL + left",   hl.dsp.exec_cmd("python3 " .. inf .. "resize_window.py left"),  { repeating = true })
hl.bind(mainMod .. " + CTRL + right",  hl.dsp.exec_cmd("python3 " .. inf .. "resize_window.py right"), { repeating = true })
hl.bind(mainMod .. " + CTRL + up",     hl.dsp.exec_cmd("python3 " .. inf .. "resize_window.py up"),    { repeating = true })
hl.bind(mainMod .. " + CTRL + down",   hl.dsp.exec_cmd("python3 " .. inf .. "resize_window.py down"),  { repeating = true })
hl.bind(mainMod .. " + equal",         hl.dsp.exec_cmd("python3 " .. inf .. "zoom_canvas.py in"),    { repeating = true })
hl.bind(mainMod .. " + minus",         hl.dsp.exec_cmd("python3 " .. inf .. "zoom_canvas.py out"),   { repeating = true })
hl.bind(mainMod .. " + 0",             hl.dsp.exec_cmd("python3 " .. inf .. "zoom_canvas.py reset"))
hl.bind(mainMod .. " + CTRL + mouse_up",   hl.dsp.exec_cmd("python3 " .. inf .. "zoom_canvas.py in"))
hl.bind(mainMod .. " + CTRL + mouse_down", hl.dsp.exec_cmd("python3 " .. inf .. "zoom_canvas.py out"))



-- GPU 2D Camera Zoom (Scroll) & Camera Pan (Super+Ctrl+Alt+Arrows)
hl.bind(mainMod .. " + CTRL + ALT + left",        hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py right"), { repeating = true })
hl.bind(mainMod .. " + CTRL + ALT + right",       hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py left"),  { repeating = true })
hl.bind(mainMod .. " + CTRL + ALT + up",          hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py down"),  { repeating = true })
hl.bind(mainMod .. " + CTRL + ALT + down",        hl.dsp.exec_cmd("python3 " .. inf .. "move_window.py up"),    { repeating = true })

-- Layout-Adaptive Action (Adapts to active workspace's saved layout)
hl.bind(mainMod .. " + J",         hl.dsp.exec_cmd(bin .. "layout-action"))

-- Instant Non-Blocking Scroll Wheel (Zero subshells -> never freezes!)
hl.bind(mainMod .. " + mouse_down",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",           hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.focus({ workspace = "r-1" }))

-- Workspaces [1-9]
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad & Mouse Drag/Resize
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots
hl.bind("Print",           hl.dsp.exec_cmd(bin .. "rofi-screenshot"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(bin .. "rofi-record"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("bash -c 'FILE=~/Pictures/Screenshots/screenshot_$(date +%Y-%m-%d_%H-%M-%S).png; mkdir -p ~/Pictures/Screenshots && grim -g \"$(slurp)\" \"$FILE\" && wl-copy < \"$FILE\" && notify-send -u low -i \"$FILE\" \"Screenshot Saved\" \"Copied to clipboard\"'"))

-- Direct One-Press Hardware & Media Keys
local hw_keys = {
    { "XF86AudioRaiseVolume",  "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", true },
    { "XF86AudioLowerVolume",  "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",      true },
    { "XF86AudioMute",         "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",     false },
    { "XF86AudioMicMute",      "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",   false },
    { "XF86MonBrightnessUp",   "brightnessctl -e4 -n2 set 10%+",                  true },
    { "XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 10%-",                  true },
    { "XF86AudioNext",         "playerctl next",                                  false },
    { "XF86AudioPause",        "playerctl play-pause",                            false },
    { "XF86AudioPlay",         "playerctl play-pause",                            false },
    { "XF86AudioPrev",         "playerctl previous",                              false },
}
for _, k in ipairs(hw_keys) do
    hl.bind(k[1], hl.dsp.exec_cmd(k[2]), { locked = true, repeating = k[3] })
end

-- Control Center Settings Menu
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd(bin .. "control-center"))
