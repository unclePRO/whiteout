// Switches between white and black mode. The sun turns into the moon (and back) when the mode changes.
// It shows the mode you are in now; it follows Super+Shift+T too, because it reads the same theme file.
import Quickshell
import QtQuick

BarButton {
    id: root
    onBar: true

    width: 30
    height: 26

    readonly property bool dark: Theme.mode === "black"

    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/whiteout-theme", "toggle"])

    Item {
        anchors.centerIn: parent
        width: 18
        height: 18

        Icon {
            anchors.centerIn: parent
            name: "sun"
            size: 18
            color: Theme.barText
            opacity: root.dark ? 0 : 1
            rotation: root.dark ? 90 : 0
            scale: root.dark ? 0.4 : 1
            Behavior on opacity { NumberAnimation { duration: 260 } }
            Behavior on rotation { NumberAnimation { duration: 360; easing.type: Easing.OutBack } }
            Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        }

        Icon {
            anchors.centerIn: parent
            name: "moon"
            size: 18
            color: Theme.barText
            opacity: root.dark ? 1 : 0
            rotation: root.dark ? 0 : -90
            scale: root.dark ? 1 : 0.4
            Behavior on opacity { NumberAnimation { duration: 260 } }
            Behavior on rotation { NumberAnimation { duration: 360; easing.type: Easing.OutBack } }
            Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        }
    }
}
