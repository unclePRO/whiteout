// A small battery with a percentage next to it, for devices such as headphones:
//   DeviceBattery { level: 0.8 }      (level is 0 to 1)
import QtQuick

Row {
    id: root

    property real level: 0
    readonly property bool low: level <= 0.15
    readonly property color tint: low ? Theme.danger : Theme.text

    spacing: 5

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 10

        Rectangle {
            width: 18
            height: 10
            radius: 2.5
            color: "transparent"
            border.width: 1
            border.color: root.tint

            Rectangle {
                x: 2
                y: 2
                height: parent.height - 4
                width: Math.max(1, (parent.width - 4) * Math.max(0, Math.min(1, root.level)))
                radius: 1
                color: root.tint
            }
        }

        Rectangle {
            x: 18
            y: 3
            width: 2
            height: 4
            radius: 1
            color: root.tint
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.level * 100) + "%"
        color: root.tint
        font.pixelSize: 11
    }
}
