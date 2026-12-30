-- Keybindings. See https://wiki.hypr.land/configuring/core/binds/
local p = require("modules/programs")
local mainMod, terminal, fileManager, menu, browser = p.mainMod, p.terminal, p.fileManager, p.menu, p.browser

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Apps
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))

-- Windows: fullscreen, maximize, move, resize, cycle, tabs
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))  -- real fullscreen
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))  -- fill the screen, keep the bar and gaps
hl.bind(mainMod .. " + CTRL + F",  hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle" })) -- app thinks it is fullscreen, the window is not
hl.bind(mainMod .. " + SPACE",     hl.dsp.window.swap({ next = true }))                                    -- swap with the next window
hl.bind(mainMod .. " + DELETE",    hl.dsp.exec_cmd("hyprctl kill"))                                        -- then click a frozen window to kill it
hl.bind("ALT + Tab",               function()                                                              -- cycle windows
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
hl.bind("ALT + SHIFT + Tab",       function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Move a window with Super + Ctrl + arrows; resize with Super + Alt + arrows
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + ALT + left",   hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + right",  hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + up",     hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + down",   hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- Tabbed groups: Super + G makes the window a group; Super + Tab cycles its tabs
hl.bind(mainMod .. " + G",   hl.dsp.group.toggle())
hl.bind(mainMod .. " + TAB", hl.dsp.group.next())

-- Minimize: Super + N hides the window on a hidden workspace, Super + Shift + N shows it again
hl.bind(mainMod .. " + N",         hl.dsp.window.move({ workspace = "special:minimize", follow = false }))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.workspace.toggle_special("minimize"))

-- Reload the Hyprland config
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Copilot key (laptops that have one). The key sends Super + Shift + code 201, so:
--   tap the key             -> play / pause
--   hold it, press left     -> previous track;  hold it, press right -> next track
hl.bind(mainMod .. " + SHIFT + code:201", hl.dsp.exec_cmd("playerctl play-pause"), { release = true })
hl.bind(mainMod .. " + SHIFT + right",    hl.dsp.exec_cmd("playerctl next"))
hl.bind(mainMod .. " + SHIFT + left",     hl.dsp.exec_cmd("playerctl previous"))

-- Whiteout: switch between white and black mode
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-theme toggle"))
-- Whiteout: pick a wallpaper (file chooser)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-wallpaper pick"))

-- Whiteout: lock the screen (hypridle then runs hyprlock)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))

-- Whiteout: power menu (lock, sleep, log out, restart, shut down); press again or Esc to close it
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-power"))

-- Whiteout: screenshots (saved in ~/Pictures/Screenshots)
hl.bind("Print",          hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-screenshot area"))     -- region: save + copy
hl.bind("ALT + Print",    hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-screenshot annotate")) -- region: copy, then draw on it
hl.bind("CTRL + Print",   hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-screenshot copy"))     -- region: clipboard only
hl.bind("SHIFT + Print",  hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-screenshot full"))     -- whole screen: save + copy

-- Whiteout: clipboard history
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-clipboard"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume, microphone and LCD brightness.
-- whiteout-osd changes the value (wpctl / brightnessctl) and shows the popup in the bar.
local osd = "$HOME/.local/bin/whiteout-osd "
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(osd .. "volume up"),     { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(osd .. "volume down"),   { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(osd .. "volume mute"),   { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(osd .. "mic mute"),      { locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd(osd .. "brightness up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd(osd .. "brightness down"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
