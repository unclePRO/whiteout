-- Your own settings, from ~/.config/hypr/user/settings.lua. The installer creates that file once and never changes it.
-- (Your programs are in user/programs.lua, read by programs.lua. Your idle times are in user/idle.conf.)
local here = debug.getinfo(1, "S").source:match("^@(.*)/modules/user%.lua$")
local file = io.open((here or ((os.getenv("HOME") or "") .. "/.config/hypr")) .. "/user/settings.lua", "r")
if file then
    file:close()
    require("user/settings")
end
