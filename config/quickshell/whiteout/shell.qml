// Whiteout shell: entry point. Started by Hyprland (see config/hypr/modules/autostart.lua):
//   quickshell -c whiteout
// To restart it while testing:  pkill quickshell; quickshell -c whiteout
import Quickshell

ShellRoot {
    // One bar per screen.
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    // Notification popups (top right). This is also what starts the notification server.
    NotificationPopups {}
}
