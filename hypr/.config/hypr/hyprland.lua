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
    hl.dispatch(hl.dsp.exec_cmd("hyprctl plugin load /home/xander/.local/lib/infinite-canvas.so"))
end
load_infinite_canvas()
if hl.on then
    hl.on("config.reloaded", load_infinite_canvas)
end
