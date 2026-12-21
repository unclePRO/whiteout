// Workspace numbers. Hyprland only keeps workspaces that have windows, plus the one you are on,
// so listing the workspaces it reports shows "occupied + active". Click a number to go there.
import Quickshell.Hyprland
import QtQuick

Row {
    spacing: 2

    Repeater {
        model: Hyprland.workspaces

        delegate: BarButton {
            id: ws
            required property var modelData

            // special workspaces (scratchpad) have negative ids and are not shown
            visible: modelData.id > 0
            width: visible ? 24 : 0
            height: 26
            active: modelData.focused

            onClicked: modelData.activate()

            Text {
                anchors.centerIn: parent
                text: ws.modelData.id
                font.family: Theme.fontDisplay
                font.pixelSize: 15
                color: ws.modelData.focused ? Theme.accent : (ws.modelData.urgent ? Theme.warning : Theme.textMuted)
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }

            // marker above the number you are on (the font's drips hang below the digits)
            Rectangle {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: parent.top
                    topMargin: 1
                }
                height: 2
                radius: 1
                width: ws.modelData.focused ? 12 : 0
                color: Theme.accent
                Behavior on width {
                    NumberAnimation { duration: 180; easing.type: Easing.OutBack }
                }
            }
        }
    }
}
