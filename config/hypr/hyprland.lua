-- Whiteout - main Hyprland config (Lua).
-- This file only loads the modules in ./modules, in order. Updates replace all of them.
-- YOUR changes belong in ./user (settings.lua, programs.lua, idle.conf): updates never touch that folder.
-- Colors come from whiteout-colors.lua, which `whiteout-theme` generates for the current mode.

require("modules/env")
require("modules/monitors")
require("modules/look")
require("modules/animations")
require("modules/layouts")
require("modules/input")
require("modules/binds")
require("modules/rules")
require("modules/cracks")
require("modules/autostart")
require("modules/user")
