// The little popup that shows the volume, the microphone or the brightness for a moment.
// It sits at the bottom of the screen, over everything (also full screen windows), and lets every click through.
// whiteout-osd changes the value and then tells this file what to show:
//   quickshell -c whiteout ipc call osd popup volume 0.45 false      (kind, level 0..1, muted)
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    property string kind: "volume"   // volume, mic or brightness
    property real level: 0           // 0..1
    property bool muted: false
    property bool shown: false

    readonly property bool hasLevel: kind !== "mic"
    readonly property string iconName: {
        if (kind === "brightness")
            return "sun";
        if (kind === "mic")
            return muted ? "micMuted" : "mic";
        return muted || level <= 0.001 ? "speakerMuted" : (level < 0.45 ? "speaker1" : "speaker2");
    }
    readonly property string valueText: {
        if (kind === "mic")
            return muted ? "Microphone off" : "Microphone on";
        if (kind === "volume" && muted)
            return "Muted";
        return Math.round(level * 100) + "%";
    }

    IpcHandler {
        target: "osd"

        // must not be called "show": some Quickshell versions read that word as their own command
        function popup(kind: string, level: real, muted: bool): void {
            root.kind = kind;
            root.level = Math.max(0, Math.min(1, level));
            root.muted = muted;
            root.shown = true;
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    // One popup per screen (it appears on all of them).
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData
            screen: modelData

            anchors {
                bottom: true
            }
            margins {
                bottom: 70
            }
            // fixed size (the card inside is centered and changes its own width), so the window never resizes
            implicitWidth: 330
            implicitHeight: 84
            color: "transparent"
            // Mapped only while it is showing or fading out.
            visible: root.shown || card.opacity > 0.01
            // never reserves room and does not move for the bar or other panels
            exclusionMode: ExclusionMode.Ignore

            // An empty mask: the popup never takes a click.
            mask: Region {}

            // Hyprland matches this name in config/hypr/modules/rules.lua to blur the popup.
            WlrLayershell.namespace: "whiteout-osd"
            WlrLayershell.layer: WlrLayer.Overlay

            // soft shadow under the card
            Rectangle {
                anchors.fill: card
                anchors.margins: -2
                anchors.topMargin: 1
                anchors.bottomMargin: -4
                radius: card.radius + 2
                color: Theme.shadowColor
                opacity: card.opacity * 0.10
            }

            Rectangle {
                id: card

                anchors.horizontalCenter: parent.horizontalCenter
                y: root.shown ? 10 : 20
                width: root.hasLevel ? 292 : 20 + icon.width + 14 + label.implicitWidth + 24
                height: 52
                radius: height / 2
                // see-through: Hyprland blurs this window, so the popup is frosted like the bar
                color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.9)
                border.width: 1
                border.color: Theme.border
                opacity: root.shown ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: root.shown ? 110 : 240 }
                }
                Behavior on y {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                Behavior on width {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }

                Icon {
                    id: icon
                    anchors {
                        left: parent.left
                        leftMargin: 20
                        verticalCenter: parent.verticalCenter
                    }
                    name: root.iconName
                    size: 22
                    color: root.muted ? Theme.textMuted : Theme.text
                }

                // the bar (volume and brightness)
                Item {
                    id: bar
                    visible: root.hasLevel
                    anchors {
                        left: icon.right
                        leftMargin: 14
                        right: label.left
                        rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    height: 8

                    Rectangle {
                        anchors.fill: parent
                        radius: 4
                        color: Theme.border
                    }
                    Rectangle {
                        width: Math.max(parent.height, parent.width * root.level)
                        height: parent.height
                        radius: 4
                        color: Theme.accent
                        opacity: root.muted ? 0.3 : 1

                        Behavior on width {
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }
                        Behavior on opacity {
                            NumberAnimation { duration: 120 }
                        }
                    }
                }

                Text {
                    id: label
                    // volume and brightness: the number sits on the right of the bar.
                    // The microphone has no bar, so its words sit right next to the icon.
                    anchors.right: root.hasLevel ? parent.right : undefined
                    anchors.rightMargin: 22
                    anchors.left: root.hasLevel ? undefined : icon.right
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.hasLevel ? 44 : implicitWidth
                    horizontalAlignment: root.hasLevel ? Text.AlignRight : Text.AlignLeft
                    text: root.valueText
                    color: root.muted ? Theme.textMuted : Theme.text
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }
            }
        }
    }
}
