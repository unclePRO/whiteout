// The bell: a count of notifications you have not looked at yet. Click for the history, with a
// do-not-disturb switch and "Clear all". Right-click toggles do not disturb.
import Quickshell
import QtQuick

BarButton {
    id: root
    onBar: true
    reachRight: 6           // into the corner of the screen

    width: 30
    height: 26
    active: panel.open

    // Notifications with a higher id than this have not been seen. Opening the list sees them all.
    property int seenUpTo: 0
    readonly property int newest: Notifs.list.length > 0 ? Math.max(...Notifs.list.map(n => n.id)) : 0
    readonly property int unread: Notifs.list.filter(n => !n.lastGeneration && n.id > seenUpTo).length

    onNewestChanged: {
        if (panel.open)
            seenUpTo = newest;
    }

    onClicked: {
        panel.open = !panel.open;
        seenUpTo = newest;
    }
    onRightClicked: Notifs.dnd = !Notifs.dnd

    Icon {
        anchors.centerIn: parent
        size: 18
        name: Notifs.dnd ? "bellOff" : "bell"
        color: Notifs.dnd ? Theme.barMuted : Theme.barText
    }

    // the count badge
    Rectangle {
        visible: root.unread > 0 && !panel.open
        width: Math.max(14, badge.implicitWidth + 7)
        height: 14
        radius: 7
        x: parent.width - width - 1
        y: 0
        color: Theme.barAccent

        Text {
            id: badge
            anchors.centerIn: parent
            text: root.unread > 9 ? "9+" : root.unread
            color: Theme.barAccentContrast
            font.pixelSize: 9
            font.bold: true
        }
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 360

        Column {
            width: parent.width
            spacing: 8

            Item {
                width: parent.width
                height: 26

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    color: Theme.text
                    font.pixelSize: 14
                    font.bold: true
                }

                Row {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Do not disturb"
                        color: Theme.textMuted
                        font.pixelSize: 12
                    }

                    Rectangle {
                        width: 34
                        height: 18
                        radius: 9
                        anchors.verticalCenter: parent.verticalCenter
                        color: Notifs.dnd ? Theme.accent : Theme.border
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            y: 2
                            x: Notifs.dnd ? parent.width - width - 2 : 2
                            color: Notifs.dnd ? Theme.accentContrast : Theme.textMuted
                            Behavior on x {
                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifs.dnd = !Notifs.dnd
                        }
                    }
                }
            }

            Text {
                visible: Notifs.list.length === 0
                width: parent.width
                height: 48
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "You are all caught up"
                color: Theme.textMuted
                font.pixelSize: 13
            }

            ListView {
                id: history
                visible: Notifs.list.length > 0
                width: parent.width
                height: Math.min(contentHeight, 380)
                spacing: 6
                clip: true
                model: Notifs.list
                boundsBehavior: Flickable.StopAtBounds

                delegate: NotificationCard {
                    required property var modelData
                    notif: modelData
                    inList: true
                    width: history.width
                    onDismissed: modelData.dismiss()
                }
            }

            BarButton {
                visible: Notifs.list.length > 0
                width: parent.width
                height: 28
                cornerRadius: 6
                onClicked: Notifs.list.forEach(n => n.dismiss())

                Text {
                    anchors.centerIn: parent
                    text: "Clear all"
                    color: Theme.accent
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }
    }
}
