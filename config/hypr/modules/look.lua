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
        rounding       = 4,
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

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },
})

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background
    },
})

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})