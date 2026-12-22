// One notification: icon or picture, app name, title, text and action buttons.
// Used in the popups (top right of the screen) and in the bell's history list.
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Rectangle {
    id: card

    required property var notif
    property bool inList: false

    signal dismissed()   // the x was pressed
    signal activated()   // the card itself was clicked

    readonly property bool critical: notif.urgency === NotificationUrgency.Critical
    readonly property var buttons: Array.from(notif.actions).filter(a => a.identifier !== "default")

    readonly property string iconSource: {
        if (notif.image !== "")
            return notif.image;
        const i = notif.appIcon;
        if (i === "")
            return "";
        return (i.startsWith("/") || i.indexOf("://") >= 0) ? i : Quickshell.iconPath(i, true);
    }

    implicitHeight: content.implicitHeight + 22
    radius: 10
    color: inList ? Theme.surfaceAlt : Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.94)
    border.width: critical ? 1.5 : (inList ? 0 : 1)
    border.color: critical ? Theme.danger : Theme.border

    // clicking the card runs its default action, if it has one
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            for (const a of Array.from(card.notif.actions)) {
                if (a.identifier === "default")
                    a.invoke();
            }
            card.activated();
        }
    }

    Row {
        id: content
        x: 11
        y: 11
        width: parent.width - 22
        spacing: 11

        // picture or app icon (a bell when there is none)
        Rectangle {
            width: 38
            height: 38
            radius: 8
            color: Theme.surface
            clip: true

            Image {
                id: pic
                anchors.fill: parent
                source: card.iconSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Icon {
                anchors.centerIn: parent
                visible: !pic.visible
                name: "bell"
                size: 18
                color: Theme.textMuted
            }
        }

        Column {
            width: parent.width - 38 - 11
            spacing: 3

            Item {
                width: parent.width
                height: 16

                Text {
                    anchors {
                        left: parent.left
                        right: closeBtn.left
                        rightMargin: 6
                        verticalCenter: parent.verticalCenter
                    }
                    elide: Text.ElideRight
                    text: card.notif.appName
                    color: card.critical ? Theme.danger : Theme.textMuted
                    font.pixelSize: 11
                    font.bold: card.critical
                }

                BarButton {
                    id: closeBtn
                    width: 18
                    height: 18
                    cornerRadius: 9
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    onClicked: card.dismissed()
                    Icon {
                        anchors.centerIn: parent
                        name: "close"
                        size: 11
                        color: Theme.textMuted
                    }
                }
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: card.notif.summary
                color: Theme.text
                font.pixelSize: 13
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: card.notif.body
                color: Theme.textMuted
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: card.inList ? 2 : 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
            }

            Flow {
                width: parent.width
                spacing: 6
                visible: card.buttons.length > 0

                Repeater {
                    model: card.buttons

                    delegate: BarButton {
                        id: act
                        required property var modelData
                        width: label.implicitWidth + 20
                        height: 24
                        cornerRadius: 6
                        onClicked: {
                            act.modelData.invoke();
                            card.dismissed();
                        }
                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: act.modelData.text
                            color: Theme.accent
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }
                }
            }
        }
    }
}
