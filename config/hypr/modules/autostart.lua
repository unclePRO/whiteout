-- Autostart. See https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function()
    -- Session: share the Wayland environment with D-Bus/systemd, then start whiteout-session.target
    -- (it activates graphical-session.target, which the portals need), then the polkit agent.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start whiteout-session.target && systemctl --user start hyprpolkitagent")

    -- Unlock KWallet with your login password (needs wallet password == login password)
    hl.exec_cmd("for p in /usr/libexec/pam_kwallet_init /usr/lib/pam_kwallet_init /usr/lib64/libexec/pam_kwallet_init; do [ -x \"$p\" ] && exec \"$p\"; done")

    -- The glass behind the windows, before the first one opens (see bin/whiteout-ice)
    hl.exec_cmd("$HOME/.local/bin/whiteout-ice sync")

    -- App colors, icons and cursor for this session (Plasma gets yours back at login: ~/.config/autostart/whiteout-apps-off.desktop)
    hl.exec_cmd("$HOME/.local/bin/whiteout-apps on")

    -- Wallpaper (starts hyprpaper and applies the saved wallpaper for the current mode)
    hl.exec_cmd("$HOME/.local/bin/whiteout-wallpaper apply")

    -- The bar and the notifications (Quickshell, config in ~/.config/quickshell/whiteout).
    -- Quickshell is also the notification daemon, so no other one (mako, dunst...) may run.
    -- To restart it while testing:  pkill quickshell; quickshell -c whiteout &
    hl.exec_cmd("quickshell -c whiteout")

    -- Idle: dim, lock, screen off (see ~/.config/hypr/hypridle.conf)
    hl.exec_cmd("hypridle")

    -- Clipboard history (open it with Super+Shift+V)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
