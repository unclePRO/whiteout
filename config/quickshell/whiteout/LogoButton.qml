// The Fedora logo on the left of the bar. Click it for a small menu.
// The logo is the one your system already has (the fedora-logos package); nothing is copied into Whiteout.
import Quickshell
import QtQuick

BarButton {
    id: root
    onBar: true

    width: 28
    height: 26
    active: menu.visible

    readonly property string logo: {
        const a = Quickshell.iconPath("fedora-logo-icon", true);
        return a !== "" ? a : Quickshell.iconPath("start-here", true);
    }

    readonly property var entries: [
        { label: "Launcher", command: "$HOME/.local/bin/whiteout-launcher" },
        { label: "Wallpaper", command: "$HOME/.local/bin/whiteout-wallpaper pick" },
        { label: "Screenshot", command: "$HOME/.local/bin/whiteout-screenshot area" },
        { divider: true },
        { label: "Lock", command: "loginctl lock-session" },
        { label: "Log out", command: "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'" },
        { label: "Restart", command: "systemctl reboot" },
        { label: "Shut down", command: "systemctl poweroff" }
    ]

    Image {
        anchors.centerIn: parent
        width: 18
        height: 18
        sourceSize.width: 36
        sourceSize.height: 36
        smooth: true
        visible: root.logo !== ""
        source: root.logo
    }

    // Shown only if the system has no logo icon at all.
    Text {
        anchors.centerIn: parent
        visible: root.logo === ""
        text: "F"
        color: Theme.barAccent
        font.pixelSize: 15
        font.bold: true
    }

    onClicked: menu.visible = !menu.visible

    PopupWindow {
        id: menu

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        anchor.margins.top: 6
        grabFocus: true
        visible: false
        color: "transparent"
        implicitWidth: 190
        implicitHeight: column.implicitHeight + 16

        onVisibleChanged: {
            if (visible)
                openAnim.restart();
        }

        ParallelAnimation {
            id: openAnim
            NumberAnimation { target: panel; property: "opacity"; from: 0; to: 1; duration: 140 }
            NumberAnimation { target: panel; property: "scale"; from: 0.96; to: 1; duration: 160; easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            transformOrigin: Item.TopLeft
            radius: 8
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            Column {
                id: column
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 2

                Repeater {
                    model: root.entries

                    delegate: Item {
                        id: row
                        required property var modelData
                        width: column.width
                        height: modelData.divider ? 9 : 28

                        Rectangle {
                            visible: row.modelData.divider === true
                            anchors.centerIn: parent
                            width: parent.width - 8
                            height: 1
                            color: Theme.border
                        }

                        BarButton {
                            visible: row.modelData.divider !== true
                            anchors.fill: parent
                            cornerRadius: 5
                            onClicked: {
                                menu.visible = false;
                                Quickshell.execDetached(["sh", "-c", row.modelData.command]);
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: 10
                                    verticalCenter: parent.verticalCenter
                                }
                                text: row.modelData.label ?? ""
                                color: Theme.text
                                font.pixelSize: 13
                            }
                        }
                    }
                }
            }
        }
    }
}
