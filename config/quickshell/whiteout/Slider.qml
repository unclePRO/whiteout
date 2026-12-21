// A simple slider: drag or click the track. It never changes its own value; it only says where the
// user wants it (the moved signal), and the owner sets the real value, so the slider always shows the truth.
import QtQuick

Item {
    id: root

    property real value: 0          // 0..maximum
    property real maximum: 1
    property color fillColor: Theme.accent
    property bool dimmed: false

    signal moved(real value)

    implicitHeight: 20

    readonly property real fraction: Math.max(0, Math.min(1, value / maximum))

    Rectangle {
        id: track
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        height: 4
        radius: 2
        color: Theme.border
    }

    Rectangle {
        anchors {
            left: track.left
            verticalCenter: track.verticalCenter
        }
        width: track.width * root.fraction
        height: track.height
        radius: 2
        color: root.fillColor
        opacity: root.dimmed ? 0.4 : 1
        Behavior on width {
            enabled: !area.pressed
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        id: knob
        width: 12
        height: 12
        radius: 6
        x: track.width * root.fraction - width / 2
        anchors.verticalCenter: track.verticalCenter
        color: Theme.text
        scale: area.pressed ? 1.25 : (area.containsMouse ? 1.12 : 1.0)
        Behavior on scale {
            NumberAnimation { duration: 100 }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function set(mx) {
            root.moved(Math.max(0, Math.min(1, mx / width)) * root.maximum);
        }

        onPressed: mouse => set(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                set(mouse.x);
        }
    }
}
