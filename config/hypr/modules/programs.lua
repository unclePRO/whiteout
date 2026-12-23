-- Programs and the main modifier, shared by other modules.
-- To use another browser, terminal or file manager, edit ~/.config/hypr/user/programs.lua (updates never touch it).
local programs = {
    mainMod     = "SUPER", -- the "Windows" key
    terminal    = "$HOME/.local/bin/whiteout-terminal", -- kitty with its own random ice cracks (see bin/whiteout-ice)
    fileManager = "dolphin",
    browser     = "brave-browser --new-window", -- Super+B
    menu        = "$HOME/.local/bin/whiteout-launcher", -- fuzzel in the Whiteout colors (press it again to close it)
}

-- Yours win.
local here = debug.getinfo(1, "S").source:match("^@(.*)/modules/programs%.lua$")
local file = io.open((here or ((os.getenv("HOME") or "") .. "/.config/hypr")) .. "/user/programs.lua", "r")
if file then
    file:close()
    local yours = require("user/programs")
    if type(yours) == "table" then
        for name, command in pairs(yours) do
            programs[name] = command
        end
    end
end

return programs
