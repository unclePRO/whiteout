// Bluetooth manager. The icon shows off / on / a device is connected. Click it for:
//   - the on/off switch
//   - your paired devices (connected first), with their battery, a click to connect or disconnect,
//     and a bin to forget a device
//   - "Add device": looks for nearby devices and pairs the one you click
// The button hides itself on a machine with no Bluetooth adapter.
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import QtQml
import QtQuick

BarButton {
    id: root
    onBar: true

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter !== null && adapter.enabled
    readonly property var devices: adapter ? Array.from(adapter.devices.values) : []
    readonly property int connectedCount: devices.filter(d => d.connected).length

    // looking for new devices (only while the "Add device" view is open)
    property bool scanning: false
    // the address of the device we asked to pair, so that it is trusted and connected once it is paired
    property string pairingAddress: ""

    // paired or connected devices: connected first, then by name
    readonly property var myDevices: devices
        .filter(d => d.paired || d.connected)
        .sort((a, b) => (b.connected - a.connected) || (a.name || "").localeCompare(b.name || ""))
    // everything else that has a name (devices without one are just noise)
    readonly property var nearbyDevices: devices
        .filter(d => !d.paired && !d.connected && d.name && d.name !== "")
        .sort((a, b) => (b.pairing - a.pairing) || a.name.localeCompare(b.name))
        .slice(0, 8)

    // Battery of a device as 0..1, or -1 when it does not tell. Bluetooth reports it for some devices;
    // for others the power service (UPower) has it under the device's address.
    function batteryOf(dev) {
        if (dev.batteryAvailable)
            return dev.battery;
        const key = "dev_" + dev.address.replace(/:/g, "_");
        const list = UPower.devices ? UPower.devices.values : [];
        for (let i = 0; i < list.length; i++) {
            if (list[i].nativePath && list[i].nativePath.indexOf(key) !== -1)
                return list[i].percentage;
        }
        return -1;
    }

    visible: adapter !== null
    width: adapter !== null ? 30 : 0
    height: 26
    active: panel.open

    Icon {
        anchors.centerIn: parent
        size: 18
        name: !root.powered ? "bluetoothOff" : (root.connectedCount > 0 ? "bluetoothLinked" : "bluetooth")
        color: root.powered ? Theme.barText : Theme.barMuted
    }

    onClicked: panel.open = !panel.open

    // scan for nearby devices only while the "Add device" view is showing
    Binding {
        target: root.adapter
        property: "discovering"
        value: panel.open && root.powered && root.scanning
        when: root.adapter !== null
    }

    // when a device we asked to pair becomes paired, trust it and connect
    Instantiator {
        model: root.devices
        delegate: Connections {
            id: watcher
            required property var modelData
            target: modelData
            function onPairedChanged() {
                if (modelData.paired && root.pairingAddress === modelData.address) {
                    root.pairingAddress = "";
                    modelData.trusted = true;
                    modelData.connect();
                }
            }
        }
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 320

        onOpenChanged: {
            if (!open)
                root.scanning = false;
        }

        Column {
            width: parent.width
            spacing: 8

            // title and switch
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

            // ---- my devices ----
            Column {
                width: parent.width
                spacing: 2
                visible: root.powered && !root.scanning

                Text {
                    text: "My devices"
                    color: Theme.textMuted
                    font.pixelSize: 12
                    bottomPadding: 2
                }

                Text {
                    visible: root.myDevices.length === 0
                    text: "No devices yet. Press Add device to pair one."
                    color: Theme.textMuted
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    width: parent.width
                    topPadding: 2
                    bottomPadding: 4
                }

                Repeater {
                    model: root.myDevices

                    delegate: BarButton {
                        id: row
                        required property var modelData
                        readonly property var dev: modelData
                        readonly property real battery: root.batteryOf(dev)

                        width: parent.width
                        height: 42
                        cornerRadius: 8

                        onClicked: {
                            if (dev.connected)
                                dev.disconnect();
                            else
                                dev.connect();
                        }

                        // round badge with the Bluetooth mark
                        Rectangle {
                            id: badge
                            width: 28
                            height: 28
                            radius: 14
                            anchors {
                                left: parent.left
                                leftMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            color: row.dev.connected ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18) : Theme.surfaceAlt

                            Icon {
                                anchors.centerIn: parent
                                size: 15
                                name: row.dev.connected ? "bluetoothLinked" : "bluetooth"
                                color: row.dev.connected ? Theme.accent : Theme.textMuted
                            }
                        }

                        Column {
                            anchors {
                                left: badge.right
                                leftMargin: 10
                                right: extras.left
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 1

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: row.dev.name && row.dev.name !== "" ? row.dev.name : row.dev.address
                                color: Theme.text
                                font.pixelSize: 13
                                font.bold: row.dev.connected
                            }

                            Text {
                                text: row.dev.pairing ? "Pairing…"
                                    : (row.dev.state === 3 ? "Connecting…"
                                    : (row.dev.state === 2 ? "Disconnecting…"
                                    : (row.dev.connected ? "Connected" : "Not connected")))
                                color: row.dev.connected ? Theme.success : Theme.textMuted
                                font.pixelSize: 11
                            }
                        }

                        Row {
                            id: extras
                            spacing: 8
                            anchors {
                                right: parent.right
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }

                            DeviceBattery {
                                visible: row.dev.connected && row.battery >= 0
                                anchors.verticalCenter: parent.verticalCenter
                                level: row.battery
                            }

                            // forget this device (only shown while the pointer is over the row)
                            BarButton {
                                visible: row.hovered || forgetHover.containsMouse
                                width: 24
                                height: 24
                                cornerRadius: 6
                                anchors.verticalCenter: parent.verticalCenter
                                onClicked: row.dev.forget()

                                Icon {
                                    anchors.centerIn: parent
                                    size: 14
                                    name: "trash"
                                    color: Theme.danger
                                }

                                MouseArea {
                                    id: forgetHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.NoButton
                                }
                            }
                        }
                    }
                }
            }

            // ---- add a device ----
            Column {
                width: parent.width
                spacing: 2
                visible: root.powered && root.scanning

                Text {
                    text: "Nearby devices"
                    color: Theme.textMuted
                    font.pixelSize: 12
                    bottomPadding: 2
                }

                Text {
                    visible: root.nearbyDevices.length === 0
                    text: "Searching… put your device in pairing mode."
                    color: Theme.textMuted
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    width: parent.width
                    topPadding: 2
                    bottomPadding: 4
                    opacity: 0.55 + 0.45 * pulse.value

                    SequentialAnimation {
                        running: root.scanning && panel.open
                        loops: Animation.Infinite
                        NumberAnimation { target: pulse; property: "value"; from: 0; to: 1; duration: 700 }
                        NumberAnimation { target: pulse; property: "value"; from: 1; to: 0; duration: 700 }
                    }
                    QtObject {
                        id: pulse
                        property real value: 0
                    }
                }

                Repeater {
                    model: root.nearbyDevices

                    delegate: BarButton {
                        id: near
                        required property var modelData
                        readonly property var dev: modelData

                        width: parent.width
                        height: 38
                        cornerRadius: 8

                        onClicked: {
                            if (dev.pairing)
                                return;
                            root.pairingAddress = dev.address;
                            dev.trusted = true;
                            dev.pair();
                        }

                        Icon {
                            id: nearIcon
                            anchors {
                                left: parent.left
                                leftMargin: 12
                                verticalCenter: parent.verticalCenter
                            }
                            size: 15
                            name: "bluetooth"
                            color: Theme.textMuted
                        }

                        Text {
                            anchors {
                                left: nearIcon.right
                                leftMargin: 12
                                right: nearState.left
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            elide: Text.ElideRight
                            text: near.dev.name
                            color: Theme.text
                            font.pixelSize: 13
                        }

                        Text {
                            id: nearState
                            anchors {
                                right: parent.right
                                rightMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            text: near.dev.pairing ? "Pairing…" : "Pair"
                            color: near.dev.pairing ? Theme.accent : Theme.textMuted
                            font.pixelSize: 11
                        }
                    }
                }
            }

            Rectangle {
                visible: root.powered
                width: parent.width
                height: 1
                color: Theme.border
            }

            // Add device / Done
            BarButton {
                visible: root.powered
                width: parent.width
                height: 32
                cornerRadius: 8
                onClicked: root.scanning = !root.scanning

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        name: root.scanning ? "check" : "plus"
                        color: Theme.accent
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.scanning ? "Done" : "Add device"
                        color: Theme.accent
                        font.pixelSize: 13
                        font.bold: true
                    }
                }
            }
        }
    }
}
