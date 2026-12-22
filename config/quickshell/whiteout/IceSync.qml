import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Tells whiteout-ice when the battery saver power mode starts or ends.
//
// Terminals show a picture of cracked ice (bin/whiteout-ice). That picture costs the graphics chip a little work for
// as long as a terminal is open, so in the battery saver mode the terminals drop it and show only kitty's plain blur.
// When you leave the saver mode they get their own cracks back. Nothing is drawn here: this only calls the command.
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
