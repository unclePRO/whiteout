// Bluetooth: the icon shows on / off / a device is connected. Click for the switch, your devices
// (connected ones first) and nearby devices while the dropdown is open. The button hides itself on a
// machine with no Bluetooth adapter.
import Quickshell.Bluetooth
import QtQuick

BarButton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter !== null && adapter.enabled
    readonly property var devices: adapter ? Array.from(adapter.devices.values) : []
    readonly property int connectedCount: devices.filter(d => d.connected).length

    // connected first, then paired, then the rest by name; devices with no name are just noise
    readonly property var shownDevices: devices
        .filter(d => d.paired || d.connected || (d.name && d.name !== ""))
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || (a.name || "").localeCompare(b.name || ""))
        .slice(0, 8)

    visible: adapter !== null
    width: adapter !== null ? 30 : 0
    height: 26
    active: panel.open

    Icon {
        anchors.centerIn: parent
        size: 18
        name: !root.powered ? "bluetoothOff" : (root.connectedCount > 0 ? "bluetoothLinked" : "bluetooth")
        color: root.powered ? Theme.text : Theme.textMuted
    }

    onClicked: panel.open = !panel.open

    // look for nearby devices only while the dropdown is open
    Binding {
        target: root.adapter
        property: "discovering"
        value: panel.open && root.powered
        when: root.adapter !== null
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 300

        Column {
            width: parent.width
            spacing: 6

            Item {
                width: parent.width
                height: 24

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Bluetooth"
                    color: Theme.text
                    font.pixelSize: 14
                    font.bold: true
                }

                Rectangle {
                    width: 34
                    height: 18
                    radius: 9
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    color: root.powered ? Theme.accent : Theme.border
                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }

                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        y: 2
                        x: root.powered ? parent.width - width - 2 : 2
                        color: root.powered ? Theme.accentContrast : Theme.textMuted
                        Behavior on x {
                            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.adapter)
                                root.adapter.enabled = !root.adapter.enabled;
                        }
                    }
                }
            }

            Text {
                visible: !root.powered
                text: "Bluetooth is off"
                color: Theme.textMuted
                font.pixelSize: 12
            }

            Text {
                visible: root.powered && root.shownDevices.length === 0
                text: "Looking for devices…"
                color: Theme.textMuted
                font.pixelSize: 12
            }

            Repeater {
                model: root.powered ? root.shownDevices : []

                delegate: BarButton {
                    id: row
                    required property var modelData
                    readonly property var dev: modelData
                    readonly property bool busy: dev.pairing || dev.state === 3 || dev.state === 2

                    width: parent.width
                    height: 32
                    cornerRadius: 5

                    onClicked: {
                        if (dev.connected)
                            dev.disconnect();
                        else if (dev.paired)
                            dev.connect();
                        else
                            dev.pair();
                    }

                    Icon {
                        id: devIcon
                        anchors {
                            left: parent.left
                            leftMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        size: 15
                        name: row.dev.connected ? "bluetoothLinked" : "bluetooth"
                        color: row.dev.connected ? Theme.accent : Theme.textMuted
                    }

                    Text {
                        anchors {
                            left: devIcon.right
                            leftMargin: 10
                            right: state.left
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        elide: Text.ElideRight
                        text: row.dev.name && row.dev.name !== "" ? row.dev.name : row.dev.address
                        color: Theme.text
                        font.pixelSize: 13
                        font.bold: row.dev.connected
                    }

                    Text {
                        id: state
                        anchors {
                            right: parent.right
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        text: {
                            if (row.dev.pairing)
                                return "Pairing…";
                            if (row.dev.state === 3)
                                return "Connecting…";
                            if (row.dev.connected)
                                return row.dev.batteryAvailable ? Math.round(row.dev.battery * 100) + "%" : "Connected";
                            return row.dev.paired ? "Paired" : "Pair";
                        }
                        color: row.dev.connected ? Theme.success : Theme.textMuted
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
