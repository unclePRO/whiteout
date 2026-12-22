// The tray: a small chevron that opens a panel with the icons of background apps (Steam, OBS, Discord...).
// Left-click an icon to open the app, right-click for its menu.
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

BarButton {
    id: root
    onBar: true

    readonly property var items: SystemTray.items ? Array.from(SystemTray.items.values) : []
    // status 2 = the app asks for attention (a blue dot is shown on the chevron)
    readonly property bool attention: items.some(i => i.status === 2)

    visible: items.length > 0
    width: items.length > 0 ? 24 : 0
    height: 26
    active: panel.open

    // The menu being shown inside the panel: a stack of menu handles (the app's menu, then submenus).
    property var menuStack: []
    property string menuTitle: ""
    readonly property var currentMenu: menuStack.length > 0 ? menuStack[menuStack.length - 1] : null
    property string hoverTitle: ""

    function closeAll() {
        menuStack = [];
        panel.open = false;
    }

    Icon {
        anchors.centerIn: parent
        size: 14
        name: panel.open ? "chevronUp" : "chevronDown"
        color: Theme.barText
    }

    Rectangle {
        visible: root.attention
        width: 6
        height: 6
        radius: 3
        x: parent.width - 8
        y: 3
        color: Theme.barAccent
    }

    onClicked: {
        menuStack = [];
        panel.open = !panel.open;
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 232

        Column {
            width: parent.width
            spacing: 8

            // ---- the icons
            Flow {
                visible: root.currentMenu === null
                width: parent.width
                spacing: 6

                Repeater {
                    model: root.items

                    delegate: BarButton {
                        id: cell
                        required property var modelData
                        readonly property var app: modelData

                        width: 40
                        height: 40
                        cornerRadius: 8

                        onHoveredChanged: {
                            if (hovered)
                                root.hoverTitle = app.tooltipTitle !== "" ? app.tooltipTitle : app.title;
                        }

                        onClicked: {
                            if (app.onlyMenu && app.hasMenu) {
                                root.menuTitle = app.title;
                                root.menuStack = [app.menu];
                            } else {
                                app.activate();
                                root.closeAll();
                            }
                        }
                        onRightClicked: {
                            if (app.hasMenu) {
                                root.menuTitle = app.title;
                                root.menuStack = [app.menu];
                            }
                        }

                        Image {
                            id: appIcon
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            sourceSize: Qt.size(44, 44)
                            source: cell.app.icon
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }

                        // an app whose icon cannot be loaded shows the first letter of its name
                        Text {
                            anchors.centerIn: parent
                            visible: appIcon.status !== Image.Ready && appIcon.status !== Image.Loading
                            text: cell.app.title !== "" ? cell.app.title.charAt(0).toUpperCase() : "?"
                            color: Theme.text
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }
                }
            }

            Text {
                visible: root.currentMenu === null
                width: parent.width
                elide: Text.ElideRight
                text: root.hoverTitle !== "" ? root.hoverTitle : "Background apps"
                color: Theme.textMuted
                font.pixelSize: 11
            }

            // ---- an app's menu
            BarButton {
                visible: root.currentMenu !== null
                width: parent.width
                height: 28
                cornerRadius: 5
                onClicked: root.menuStack = root.menuStack.slice(0, -1)

                Icon {
                    id: backIcon
                    anchors {
                        left: parent.left
                        leftMargin: 6
                        verticalCenter: parent.verticalCenter
                    }
                    name: "chevronLeft"
                    size: 14
                    color: Theme.textMuted
                }
                Text {
                    anchors {
                        left: backIcon.right
                        leftMargin: 6
                        right: parent.right
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    elide: Text.ElideRight
                    text: root.menuTitle
                    color: Theme.text
                    font.pixelSize: 13
                    font.bold: true
                }
            }

            QsMenuOpener {
                id: opener
                menu: root.currentMenu
            }

            Repeater {
                model: root.currentMenu !== null ? opener.children : null

                delegate: Item {
                    id: entryRow
                    required property var modelData
                    readonly property var entry: modelData

                    width: parent.width
                    height: entry.isSeparator ? 9 : 28

                    Rectangle {
                        visible: entryRow.entry.isSeparator
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 1
                        color: Theme.border
                    }

                    BarButton {
                        visible: !entryRow.entry.isSeparator
                        anchors.fill: parent
                        cornerRadius: 5
                        opacity: entryRow.entry.enabled ? 1 : 0.4

                        onClicked: {
                            if (!entryRow.entry.enabled)
                                return;
                            if (entryRow.entry.hasChildren) {
                                root.menuStack = root.menuStack.concat([entryRow.entry]);
                            } else {
                                entryRow.entry.triggered();
                                root.closeAll();
                            }
                        }

                        Icon {
                            id: mark
                            anchors {
                                left: parent.left
                                leftMargin: 6
                                verticalCenter: parent.verticalCenter
                            }
                            size: 13
                            name: "check"
                            color: Theme.accent
                            visible: entryRow.entry.buttonType !== 0 && entryRow.entry.checkState === Qt.Checked
                        }
                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 26
                                right: more.left
                                rightMargin: 6
                                verticalCenter: parent.verticalCenter
                            }
                            elide: Text.ElideRight
                            text: entryRow.entry.text.replace(/_/g, "")
                            color: Theme.text
                            font.pixelSize: 13
                        }
                        Icon {
                            id: more
                            anchors {
                                right: parent.right
                                rightMargin: 6
                                verticalCenter: parent.verticalCenter
                            }
                            visible: entryRow.entry.hasChildren
                            name: "chevronLeft"
                            rotation: 180
                            size: 13
                            color: Theme.textMuted
                        }
                    }
                }
            }
        }
    }
}
