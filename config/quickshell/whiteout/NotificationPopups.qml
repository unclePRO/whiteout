// The notification popups in the top-right corner, under the bar.
// A popup disappears by itself after a few seconds (urgent ones stay until you close them) but the
// notification stays in the bell's history until you dismiss it. Do not disturb hides the popups.
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick

PanelWindow {
    id: win

    anchors {
        top: true
        right: true
    }
    margins {
        top: 6
        right: 12
    }
    implicitWidth: 340
    // (always mapped, 1 px tall while there is nothing to show; the empty mask lets every click through)
    implicitHeight: Math.max(1, stack.height)
    color: "transparent"

    // Only the cards take clicks; the empty part of the window lets them through.
    mask: Region {
        item: stack
    }

    // Hyprland matches this name in config/hypr/modules/rules.lua to blur the popups.
    WlrLayershell.namespace: "whiteout-notifications"

    Column {
        id: stack
        width: parent.width

        Repeater {
            model: Notifs.model

            delegate: Item {
                id: slot

                required property var modelData
                readonly property var n: modelData
                readonly property bool critical: n.urgency === NotificationUrgency.Critical

                // popups that were already there when the shell reloaded do not pop up again
                property bool shown: !n.lastGeneration && (!Notifs.dnd || critical)

                width: stack.width
                height: shown ? card.height + 8 : 0
                opacity: shown ? 1 : 0
                visible: height > 0.5 || opacity > 0.01
                clip: true

                Behavior on height {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 160 }
                }

                Timer {
                    interval: Math.min(30, slot.n.expireTimeout > 0 ? slot.n.expireTimeout : 6) * 1000
                    running: slot.shown && !slot.critical && !hover.hovered
                    onTriggered: slot.shown = false
                }

                NotificationCard {
                    id: card

                    notif: slot.n
                    width: parent.width
                    y: 0

                    // slides in from the right when it appears
                    property real slide: 360
                    x: slide
                    Behavior on x {
                        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
                    }
                    Component.onCompleted: slide = 0

                    onActivated: slot.shown = false
                    onDismissed: slot.n.dismiss()

                    HoverHandler {
                        id: hover
                    }
                }
            }
        }
    }
}
