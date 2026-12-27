--    __  _____  _____      __  ____  ____
--   /  |/  / / / / / | /| / / / __ \/ __/
--  / /|_/ / /_/_  _/ |/ |/ / / /_/ /\ \  
-- /_/  /_/____//_/ |__/|__/  \____/___/
--   
-- Advanced configuration for Hyprland

-- FUNCTIONS
require("functions")

-- MONITORS
-- The installer writes a machine-specific override to the state directory when
-- the shipped dual-monitor profile does not match the connected outputs.
local monitor_override = os.getenv("HOME") .. "/.local/state/phdotfiles/monitors.lua"
local monitor_file = io.open(monitor_override, "r")
if monitor_file then
    monitor_file:close()
    dofile(monitor_override)
else
    require("monitors")
end
require("conf.monitor")

-- WORKSPACES
require("workspaces")

-- INPUT
require("input")

-- GESTURE
require("gestures")

-- AUTOSTART
require("conf.autostart")

-- COLORS
require("colors")

-- CONFIGURATION
require("conf.environment")
require("conf.window")
require("conf.decoration")
require("conf.layout")
require("conf.workspace")
require("conf.misc")
require("conf.keybinding")
require("conf.windowrule")
require("conf.animation")
require("conf.phdotfiles")

-- CUSTOM
local f = io.open(os.getenv("HOME") .. "/.config/hypr/custom.lua", "r")
if f then
    f:close()
    require("custom")
end

-- HYPRMOD
require("hyprland-gui")
