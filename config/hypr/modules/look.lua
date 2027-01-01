-- Look and feel: gaps, borders, rounding, shadow, blur, misc.
-- Refer to https://wiki.hypr.land/configuring/core/config-options/

-- Theme colors. whiteout-theme writes ~/.config/hypr/whiteout-colors.lua for the current mode.
-- If it does not exist yet, fall back to Hyprland's stock border colors.
local ok, colors = pcall(require, "whiteout-colors")
local active_border, inactive_border
if ok and type(colors) == "table" then
    active_border   = "rgba(" .. colors.raw.accent .. "ff)"
    inactive_border = "rgba(" .. colors.raw.border .. "cc)"
else
    active_border   = "rgba(33ccffee)"
    inactive_border = "rgba(595959aa)"
end

-- Glass. There are three kinds, and whiteout-ice picks the one that fits (see bin/whiteout-ice):
--   its own       Whiteout's glass (assets/glass/whiteout.glsl): a polished edge that bends the light the way real glass does,
--                 and cracks in the terminals. whiteout-ice loads it into Hyprland and leaves the file glass-own.
--   Hyprland's    "acrylic", the glass that comes with Hyprland. It steps in when ours does not fit your Hyprland.
--   plain blur    "kawase", the cheapest: in the battery saver power mode (the file glass-lite), on battery if you turned on
--                 whiteout-battery (the file battery-glass), and all the time after "whiteout-ice glass off" (glass-off).
local state = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")) .. "/whiteout/"
local function noted(name)
    local file = io.open(state .. name, "r")
    if file then
        file:close()
    end
    return file ~= nil
end
local pane = ok and type(colors) == "table" and colors.glass or { tint = "rgba(eef5ff14)", brightness = 1.0 }
local acrylic
if noted("glass-own") then
    acrylic = {
        clarity    = 0.25,   -- how much of the sharp background shows through the frost (0 = only blur, 1 = clear glass)
        refraction = 48,     -- the farthest the glass may bend a ray, in pixels (48 is the most Hyprland allows)
        bulb       = 26,     -- how wide the polished round edge is, in pixels
        aberration = 0.05,   -- the faint color split at the edge (0 to 0.25)
        tint       = pane.tint,
    }
else
    -- Hyprland's glass bends light outwards, so a strong edge would show a pale frame around every window: keep it gentle
    acrylic = { clarity = 0.25, refraction = 12, bulb = 36, aberration = 0.02, tint = (pane.tint:gsub("%x%x%)$", "14)")) }
end

hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 6,

        border_size = 1,

        col = {
            active_border   = active_border,
            inactive_border = inactive_border,
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,   -- the glass bends light around the corners, which needs a real curve (4 = nearly square)
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 8,
            render_power = 3,
            color        = 0x66000000,
        },

        -- What is behind anything see-through (kitty, the bar, menus, notifications, the launcher).
        blur = {
            enabled    = true,
            variant    = (noted("glass-lite") or noted("battery-glass") or noted("glass-off")) and "kawase" or "acrylic",
            size       = 6,       -- more size and passes = softer, but more work for the graphics chip
            passes     = 2,
            noise      = 0.02,    -- a little grain so the glass does not look like flat paint
            contrast   = 0.9,
            brightness = pane.brightness,   -- black mode dims what is behind, so text stays readable on a bright wallpaper
            vibrancy   = 0.25,
            acrylic    = acrylic,

            popups    = true,    -- right-click menus and dropdowns of apps get glass too
            popups_ignorealpha = 0.2,
        },
    },
})

-- The tabs of a window group (Super + G): small panes in the colors of the mode. The open one has a hint of the accent,
-- like the selected row in the launcher.
if ok and type(colors) == "table" then
    local raw, open = colors.raw, ""
    for i = 1, 5, 2 do
        local a, b = tonumber(raw.surface:sub(i, i + 1), 16), tonumber(raw.accent:sub(i, i + 1), 16)
        open = open .. string.format("%02x", math.floor(a + (b - a) * 0.25 + 0.5))
    end
    hl.config({
        group = {
            col = {
                border_active          = active_border,
                border_inactive        = inactive_border,
                border_locked_active   = active_border,
                border_locked_inactive = inactive_border,
            },
            groupbar = {
                font_size        = 10,
                height           = 20,
                gradients        = true,    -- a filled tab instead of a thin line
                indicator_height = 0,
                gaps_in          = 2,
                gaps_out         = 2,
                rounding         = 6,
                gradient_rounding           = 6,
                gradient_round_only_edges   = false,
                blur             = true,
                text_color          = "rgba(" .. raw.text .. "ff)",
                text_color_inactive = "rgba(" .. raw.textMuted .. "ff)",
                col = {
                    active          = "rgba(" .. open .. "e6)",
                    inactive        = "rgba(" .. raw.surface .. "e6)",
                    locked_active   = "rgba(" .. open .. "e6)",
                    locked_inactive = "rgba(" .. raw.surface .. "e6)",
                },
            },
        },
    })
end

hl.config({
    misc = {
        force_default_wallpaper = 0,     -- 0 = never show Hyprland's built-in mascot wallpapers (hyprpaper handles wallpapers)
        allow_session_lock_restore = true,  -- if the lock screen ever crashes, whiteout-lock may start it again (it stays locked)
        disable_hyprland_logo   = true,  -- no Hyprland logo behind windows
    },
})

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})
