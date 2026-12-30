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
    blur_popups  = true,      -- the menus of the bar are frosted glass, too
    ignore_alpha = 0.5,
})

-- Lone window = no gaps, no border, no rounding ("smart gaps"). The moment a second tiled window
-- appears on the workspace, borders and gaps come back. Floating windows are not affected.
-- The s[false] part ignores special workspaces (scratchpads). See wiki: configuring > code snippets.
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]s[false]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0 })
hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, rounding    = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]s[false]"   }, border_size = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]s[false]"   }, rounding    = 0 })

-- Glass for the notification popups (drawn slightly see-through by the bar, this blurs what is behind).
hl.layer_rule({
    name  = "whiteout-notifications-blur",
    match = { namespace = "^whiteout-notifications$" },

    blur         = true,
    ignore_alpha = 0.3,
})

-- Glass for the app launcher (fuzzel, see themes/templates/fuzzel.ini.tpl).
hl.layer_rule({
    name  = "whiteout-launcher-blur",
    match = { namespace = "^launcher$" },

    blur         = true,
    ignore_alpha = 0.3,
})

-- Glass for the volume / brightness popup (config/quickshell/whiteout/Osd.qml).
hl.layer_rule({
    name  = "whiteout-osd-blur",
    match = { namespace = "^whiteout-osd$" },

    blur         = true,
    ignore_alpha = 0.3,
})

-- Glass for the full-screen power menu (config/quickshell/whiteout/PowerMenu.qml).
hl.layer_rule({
    name  = "whiteout-power-blur",
    match = { namespace = "^whiteout-power$" },

    blur         = true,
    ignore_alpha = 0.1,
    animation    = "fade",   -- it covers the whole screen, so it must not zoom in like a small menu
})

-- The frozen picture shown while a screenshot region is picked (config/quickshell/whiteout/Freeze.qml):
-- it must be there at once, not fade in over the moving screen.
hl.layer_rule({
    name  = "whiteout-freeze-noanim",
    match = { namespace = "^whiteout-freeze$" },

    no_anim = true,
})

-- Glass for ordinary apps. kitty makes itself translucent (see config/kitty), but most apps draw an
-- opaque window, so Hyprland has to make them see-through. Add the classes you like to this list
-- (find a class with: hyprctl clients | grep class). "0.88" = 88% opaque, the rest shows blurred glass.
-- Do NOT add browsers or video players: their pages would turn see-through too.
local glass_apps = {
    ["org.kde.dolphin"] = 0.88,
    ["pavucontrol"]     = 0.88,
}
for class, opacity in pairs(glass_apps) do
    hl.window_rule({
        name  = "whiteout-glass-" .. class,
        match = { class = "^" .. class .. "$" },

        opacity = tostring(opacity) .. " override " .. tostring(opacity) .. " override",
    })
end
