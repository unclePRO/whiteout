import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Tells whiteout-battery when the charger is plugged in or out. That command does nothing until you turn it on
// with "whiteout-battery on". Nothing is drawn here and nothing is polled.
Scope {
    id: root

    readonly property bool battery: UPower.onBattery

    function sync() {
        Quickshell.execDetached([
            Quickshell.env("HOME") + "/.local/bin/whiteout-battery", "sync", root.battery ? "battery" : "charger"
        ]);
    }

    onBatteryChanged: settle.restart()
    Component.onCompleted: settle.restart()

    // UPower needs a moment after the start, and a loose plug can flicker
    Timer {
        id: settle
        interval: 2000
        onTriggered: root.sync()
    }
}
