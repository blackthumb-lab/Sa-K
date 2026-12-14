require('modules.environment_variables')
require('modules.keybinds')
require('modules.autostart')
require('modules.monitors')
require('modules.look_and_feel')
require('modules.layout')
require('modules.misc')
require('modules.input')
require('modules.window_rules')
require("modules.workspace_layouts")

-- Auto-load custom C++ GPU Infinite Canvas plugin on startup & config reload
local function load_infinite_canvas()
end
load_infinite_canvas()
if hl.on then
    hl.on("config.reloaded", load_infinite_canvas)
end

-- Hyprtasking Spatial 2D Canvas Overview
local function load_spatial_canvas()
    if hl.plugin and hl.plugin.load then
        hl.plugin.load("/home/xander/.local/lib/libhyprtasking.so")
        hl.plugin.load("/home/xander/.local/lib/infinite-canvas.so")
    else
        hl.exec_cmd("hyprctl plugin load /home/xander/.local/lib/libhyprtasking.so")
        hl.exec_cmd("hyprctl plugin load /home/xander/.local/lib/infinite-canvas.so")
    end
end
load_spatial_canvas()
if hl.on then
    hl.on("config.reloaded", load_spatial_canvas)
end

hl.config({
    plugin = {
        hyprtasking = {
            layout = "linear",
            gap_size = 14,
            bg_color = -2012147439,
            border_size = 0,
            exit_on_hovered = false,
            linear = {
                top = false,
                height = 230,
                scroll_speed = 1.0,
                blur = true,
            },
        },
    },
})
