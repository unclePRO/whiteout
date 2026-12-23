-- YOUR Hyprland settings. Whiteout updates never change this file.
-- It is loaded last, so what you write here wins. After a change run:  hyprctl reload
-- If something is wrong in here, Hyprland shows the line at the top of the screen and everything else keeps working.
-- The examples are switched off with "--". Remove it to use one. All settings: https://wiki.hypr.land

-- Your keyboard, mouse and touchpad
-- hl.config({ input = { kb_layout = "us,in", touchpad = { natural_scroll = true } } })

-- Gaps, borders and corners
-- hl.config({ general = { gaps_in = 4, gaps_out = 10, border_size = 2 }, decoration = { rounding = 14 } })

-- One screen exactly (names and modes: hyprctl monitors)
-- hl.monitor({ output = "eDP-1", mode = "1920x1200@144", position = "0x0", scale = 1.25 })

-- A new shortcut
-- hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("discord"))

-- Change a Whiteout shortcut: unbind it first, or both actions run
-- hl.unbind("SUPER + M")
-- hl.bind("SUPER + M", hl.dsp.exec_cmd("$HOME/.local/bin/whiteout-power"))

-- Start something when you log in
-- hl.on("hyprland.start", function() hl.exec_cmd("discord --start-minimized") end)

-- Open an app on a certain workspace (class: hyprctl clients | grep class)
-- hl.window_rule({ match = { class = "^discord$" }, workspace = "5" })
