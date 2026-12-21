-- Window and layer rules. See https://wiki.hypr.land/configuring/core/rules/

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Frosted glass for the Quickshell bar. White mode draws the bar translucent, so this blur shows;
-- black mode is solid. ignore_alpha keeps the bar's faint shadow from being blurred.
hl.layer_rule({
    name  = "whiteout-bar-blur",
    match = { namespace = "^whiteout-bar$" },

    blur         = true,
    ignore_alpha = 0.5,
})
