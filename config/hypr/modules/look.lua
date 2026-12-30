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

-- Glass. "acrylic" is Hyprland's liquid glass: the edges of a window bend what is behind them, like a thick pane.
-- It has to be worked out live, so it costs the graphics chip more than "kawase" (plain frosted blur).
-- The plain blur is used in the battery saver power mode (whiteout-ice leaves the file glass-lite), and on battery
-- if you turned on whiteout-battery (it leaves the file battery-glass).
local GLASS = "acrylic"
local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
for _, name in ipairs({ "glass-lite", "battery-glass" }) do
    local lite = io.open(state .. "/whiteout/" .. name, "r")
    if lite then
        lite:close()
        GLASS = "kawase"
    end
end
local pane = ok and type(colors) == "table" and colors.glass or { tint = "rgba(eef5ff14)", brightness = 1.0 }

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
            variant    = GLASS,
            size       = 8,       -- more size and passes = softer, but more work for the graphics chip
            passes     = 3,
            noise      = 0.02,    -- a little grain so the glass does not look like flat paint
            contrast   = 0.9,
            brightness = pane.brightness,   -- black mode dims what is behind, so text stays readable on a bright wallpaper
            vibrancy   = 0.25,

            acrylic = {
                clarity    = 0.22,   -- how much sharp background shows through the frost (0 = only blur, 1 = clear glass)
                refraction = 40,     -- how far the edge bends the background, in pixels (0 to 48)
                bulb       = 40,     -- how wide the curved edge is, in pixels
                aberration = 0.10,   -- the faint color split at the edge (0 to 0.25)
                tint       = pane.tint,
            },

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
