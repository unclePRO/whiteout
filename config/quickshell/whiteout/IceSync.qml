import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Tells whiteout-ice when the battery saver power mode starts or ends.
//
// The glass (bin/whiteout-ice) gives the graphics chip a little work whenever something behind it changes, so in the battery
// saver mode there is only a plain blur, and the terminals get more solid. When you leave the saver mode the glass and the
// cracks come back. Nothing is drawn here: this only calls the command.
Scope {
    id: root

    readonly property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver

    function sync() {
        Quickshell.execDetached([
            Quickshell.env("HOME") + "/.local/bin/whiteout-ice", "sync", "--reload",
            "--profile", root.saver ? "power-saver" : "balanced"
        ]);
    }

    onSaverChanged: sync()
    Component.onCompleted: sync()
}
