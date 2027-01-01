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

    // The popup for the volume, microphone and brightness keys (see bin/whiteout-osd).
    Osd {}
    // The full-screen power menu (see bin/whiteout-power).
    PowerMenu {}
    // Holds the screen still while a screenshot region is picked (see bin/whiteout-screenshot).
    Freeze {}
    // Tells the glass when the battery saver starts or ends (see bin/whiteout-ice).
    IceSync {}
    // Tells whiteout-battery about the charger (see bin/whiteout-battery).
    BatterySync {}
}
