// A dropdown that opens under a bar icon. Put the content inside it and set anchor.item to the icon:
//   DropPanel { anchor.item: root; open: false; panelWidth: 300;  Text { ... } }
// Set "open" to show it. With hoverOnly the panel is a tooltip: it does not grab the mouse or the keyboard.
import Quickshell
import QtQuick

PopupWindow {
    id: root

    property bool open: false
    property bool hoverOnly: false
    property int panelWidth: 280
    property int padding: 12
    property int gap: 10               // clear space between the bar and the panel (the window is see-through there)
    default property alias content: slot.data

    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    grabFocus: !hoverOnly
    color: "transparent"
    visible: open
    implicitWidth: panelWidth
    implicitHeight: slot.childrenRect.height + padding * 2 + gap

    onVisibleChanged: {
        if (visible)
            openAnim.restart();
        else if (open)
            open = false; // grabFocus closed it (click elsewhere): keep our flag in step
    }

    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: panel; property: "opacity"; from: 0; to: 1; duration: 140 }
        NumberAnimation { target: panel; property: "scale"; from: 0.96; to: 1; duration: 170; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: panel
        anchors {
            fill: parent
            topMargin: root.gap
        }
        transformOrigin: Item.TopRight
        radius: 10
        // slightly see-through: Hyprland blurs popups, so dropdowns are frosted like the bar
        color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.9)
        border.width: 1
        border.color: Theme.border

        Item {
            id: slot
            x: root.padding
            y: root.padding
            width: parent.width - root.padding * 2
            height: childrenRect.height
        }
    }
}
