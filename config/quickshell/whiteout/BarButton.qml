// A clickable area with the bar's hover and click animations:
//   hover: soft accent wash, a small lift
//   click: press-down, then a ripple from the click point
// Put anything inside it. Size it from outside (width/height).
import QtQuick

Item {
    id: root

    property bool active: false        // keeps the wash on, e.g. for the open menu
    property bool onBar: false         // true for the buttons on the bar itself, false inside menus
    readonly property color tone: onBar ? Theme.barAccent : Theme.accent
    property real cornerRadius: Theme.radius
    // How far the mouse area goes beyond the button. On the bar it fills the bar's full height, so a button also works
    // with the pointer pushed against the top of the screen, which is where it usually lands.
    property int reachY: onBar ? Math.ceil((Theme.barHeight - height) / 2) : 0
    property int reachLeft: 0
    property int reachRight: 0
    default property alias content: slot.data

    signal clicked()
    signal rightClicked()

    readonly property bool hovered: area.containsMouse
    readonly property bool pressed: area.pressed

    scale: pressed ? 0.93 : (hovered ? 1.05 : 1.0)
    Behavior on scale {
        NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
    }

    property real wash: pressed ? 0.28 : (hovered ? 0.16 : (active ? 0.12 : 0.0))
    Behavior on wash {
        NumberAnimation { duration: 140 }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, root.wash)
        clip: true

        Rectangle {
            id: ripple
            property real size: 0
            property real cx: 0
            property real cy: 0
            x: cx - size / 2
            y: cy - size / 2
            width: size
            height: size
            radius: size / 2
            opacity: 0
            color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.45)
        }
    }

    ParallelAnimation {
        id: rippleAnim
        NumberAnimation { target: ripple; property: "size"; from: 0; to: Math.max(root.width, root.height) * 2.2; duration: 380; easing.type: Easing.OutCubic }
        NumberAnimation { target: ripple; property: "opacity"; from: 0.9; to: 0; duration: 380; easing.type: Easing.OutQuad }
    }

    MouseArea {
        id: area
        anchors {
            fill: parent
            topMargin: -root.reachY
            bottomMargin: -root.reachY
            leftMargin: -root.reachLeft
            rightMargin: -root.reachRight
        }
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            ripple.cx = mouse.x - root.reachLeft;
            ripple.cy = mouse.y - root.reachY;
            rippleAnim.restart();
        }
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
    }

    // above the click area, so a button inside this button (such as the bin in a row) gets its own clicks
    Item {
        id: slot
        anchors.fill: parent
    }
}
