-- Autostart. See https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function()
    -- Let D-Bus services (portals, notifications) see the Wayland session
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Polkit agent: lets apps ask for your admin password
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    -- Wallpaper (starts hyprpaper and applies the saved wallpaper for the current mode)
    hl.exec_cmd("$HOME/.local/bin/whiteout-wallpaper apply")

    -- Notifications (temporary daemon until the Quickshell one exists)
    hl.exec_cmd("mako")

    -- Idle: dim, lock, screen off (see ~/.config/hypr/hypridle.conf)
    hl.exec_cmd("hypridle")

    -- Clipboard history (open it with Super+Shift+V)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
