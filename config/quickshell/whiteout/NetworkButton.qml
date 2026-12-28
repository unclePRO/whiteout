// One network icon, like Windows: the connection you are actually using. Ethernet wins when a cable is
// plugged in, otherwise Wi-Fi with its signal strength, otherwise "offline". Click for a dropdown that
// lists both the wired connection and the Wi-Fi networks.
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

BarButton {
    id: root
    onBar: true

    width: 30
    height: 26
    active: panel.open

    function list(model) { // the model's items as a plain array
        return model ? Array.from(model.values) : [];
    }

    // ConnectionState values (Quickshell.Networking). The enum name itself does not resolve in the real
    // Quickshell 0.3 ("ConnectionState is not defined"), so the numbers are used: Connecting=1, Connected=2.
    readonly property int stConnected: 2
    readonly property int stConnecting: 1
    readonly property int secOpen: WifiSecurityType.Open

    readonly property var devices: list(Networking.devices)
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wiredUp: wiredDevices.some(d => d.up)
    readonly property var wifiNetworks: wifiDevice
        ? list(wifiDevice.networks).sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
        : []
    readonly property var wifiActive: wifiNetworks.find(n => n.connected) ?? null
    readonly property bool wifiUp: wifiActive !== null
    readonly property int level: wifiUp ? Math.max(1, Math.min(3, Math.ceil(wifiActive.signalStrength * 3))) : 0

    // Cables. Quickshell builds from before April 2026 do not know wired devices at all, so NetworkManager is asked
    // directly: "nmcli monitor" says when something changed, and only then the list is read again.
    property var wiredDevices: []   // [{ name, up, text }]

    function readWired(text) {
        const found = [];
        for (const line of text.split("\n")) {
            const parts = line.split(":");      // interface:ethernet:state
            if (parts.length < 3 || parts[1] !== "ethernet" || parts[2] === "unmanaged")
                continue;
            const state = parts[2];
            const up = state.startsWith("connected");
            found.push({
                name: parts[0], up: up,
                text: up ? "Connected" : state.startsWith("connecting") ? "Connecting…"
                    : state === "unavailable" ? "No cable" : "Not connected"
            });
        }
        if (JSON.stringify(found) !== JSON.stringify(root.wiredDevices))
            root.wiredDevices = found;
    }

    Process {
        id: wiredList
        running: true
        environment: ({ LC_ALL: "C" })
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "device"]
        stdout: StdioCollector {
            onStreamFinished: root.readWired(text)
        }
    }
    Process {
        id: wiredWatch
        running: true
        environment: ({ LC_ALL: "C" })
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: wiredSoon.restart()
        }
        onRunningChanged: if (!running) watchAgain.start()
    }
    Timer { // a plug makes several lines at once
        id: wiredSoon
        interval: 300
        onTriggered: wiredList.running = true
    }
    Timer { // NetworkManager was restarted
        id: watchAgain
        interval: 10000
        onTriggered: {
            wiredWatch.running = true;
            wiredList.running = true;
        }
    }

    // Join a new, protected network. Older Quickshell builds have no connectWithPsk; nmcli then reads the
    // password from its input, so it never shows up in the list of running programs.
    function join(network, password) {
        if (typeof network.connectWithPsk === "function") {
            network.connectWithPsk(password);
            return;
        }
        joiner.password = password;
        joiner.command = ["nmcli", "--ask", "device", "wifi", "connect", network.name];
        joiner.stdinEnabled = true;
        joiner.running = true;
    }
    Process {
        id: joiner
        property string password: ""
        onRunningChanged: {
            if (running) {
                write(password + "\n");
                password = "";
                stdinEnabled = false;   // closes its input
            }
        }
    }

    function iconFor(strength) { // icon name for a signal strength 0..1
        return "wifi" + Math.max(1, Math.min(3, Math.ceil(strength * 3)));
    }

    Icon {
        anchors.centerIn: parent
        size: 18
        color: (root.wiredUp || root.wifiUp) ? Theme.barText : Theme.barMuted
        name: root.wiredUp ? "ethernet" : (root.wifiUp ? "wifi" + root.level : "wifiOff")
    }

    onClicked: panel.open = !panel.open

    // Look for networks only while the dropdown is open.
    Binding {
        target: root.wifiDevice
        property: "scannerEnabled"
        value: panel.open
        when: root.wifiDevice !== null
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 300

        Column {
            width: parent.width
            spacing: 6

            // header: title and the Wi-Fi switch
            Item {
                width: parent.width
                height: 24

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Network"
                    color: Theme.text
                    font.pixelSize: 14
                    font.bold: true
                }

                Row {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Wi-Fi"
                        color: Theme.textMuted
                        font.pixelSize: 12
                    }

                    Rectangle {
                        id: sw
                        width: 34
                        height: 18
                        radius: 9
                        anchors.verticalCenter: parent.verticalCenter
                        color: Networking.wifiEnabled ? Theme.accent : Theme.border
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            y: 2
                            x: Networking.wifiEnabled ? parent.width - width - 2 : 2
                            color: Networking.wifiEnabled ? Theme.accentContrast : Theme.textMuted
                            Behavior on x {
                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                        }
                    }
                }
            }

            // wired connections
            Repeater {
                model: root.wiredDevices

                delegate: Item {
                    id: wiredRow
                    required property var modelData
                    width: parent.width
                    height: 28

                    Icon {
                        id: wiredIcon
                        anchors.verticalCenter: parent.verticalCenter
                        size: 16
                        name: "ethernet"
                        color: wiredRow.modelData.up ? Theme.text : Theme.textMuted
                    }
                    Text {
                        anchors {
                            left: wiredIcon.right
                            leftMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        text: "Wired (" + wiredRow.modelData.name + ")"
                        color: Theme.text
                        font.pixelSize: 13
                    }
                    Text {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        text: wiredRow.modelData.text
                        color: wiredRow.modelData.up ? Theme.success : Theme.textMuted
                        font.pixelSize: 12
                    }
                }
            }

            Rectangle {
                visible: root.wiredDevices.length > 0 && root.wifiDevice !== null
                width: parent.width
                height: 1
                color: Theme.border
            }

            Text {
                visible: root.wifiDevice !== null && !Networking.wifiEnabled
                text: "Wi-Fi is off"
                color: Theme.textMuted
                font.pixelSize: 12
            }

            Text {
                visible: root.wifiDevice === null && root.wiredDevices.length === 0
                text: "No network devices found"
                color: Theme.textMuted
                font.pixelSize: 12
            }

            // Wi-Fi networks (the strongest first, the one you are on at the top)
            Repeater {
                model: Networking.wifiEnabled ? root.wifiNetworks.slice(0, 8) : []

                delegate: Column {
                    id: net
                    required property var modelData
                    property bool askPassword: false
                    width: parent.width
                    spacing: 4

                    readonly property bool secured: modelData.security !== root.secOpen

                    BarButton {
                        width: parent.width
                        height: 30
                        cornerRadius: 5
                        onClicked: {
                            if (net.modelData.connected)
                                net.modelData.disconnect();
                            else if (net.modelData.known || !net.secured)
                                net.modelData.connect();
                            else
                                net.askPassword = !net.askPassword;
                        }

                        Icon {
                            id: netIcon
                            anchors {
                                left: parent.left
                                leftMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            size: 16
                            name: root.iconFor(net.modelData.signalStrength)
                            color: net.modelData.connected ? Theme.accent : Theme.text
                        }
                        Text {
                            anchors {
                                left: netIcon.right
                                leftMargin: 10
                                right: tag.left
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            elide: Text.ElideRight
                            text: net.modelData.name
                            color: Theme.text
                            font.pixelSize: 13
                            font.bold: net.modelData.connected
                        }
                        Row {
                            id: tag
                            anchors {
                                right: parent.right
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 6
                            Text {
                                visible: net.modelData.connected || net.modelData.state === root.stConnecting
                                anchors.verticalCenter: parent.verticalCenter
                                text: net.modelData.connected ? "Connected" : "Connecting…"
                                color: net.modelData.connected ? Theme.success : Theme.textMuted
                                font.pixelSize: 11
                            }
                            Icon {
                                visible: net.secured
                                anchors.verticalCenter: parent.verticalCenter
                                size: 12
                                name: "lock"
                                color: Theme.textMuted
                            }
                        }
                    }

                    // password prompt for a new, protected network
                    Rectangle {
                        visible: net.askPassword
                        width: parent.width
                        height: 30
                        radius: 5
                        color: Theme.surfaceAlt
                        border.width: 1
                        border.color: Theme.border

                        TextInput {
                            id: pass
                            anchors {
                                left: parent.left
                                leftMargin: 10
                                right: go.left
                                rightMargin: 6
                                verticalCenter: parent.verticalCenter
                            }
                            echoMode: TextInput.Password
                            color: Theme.text
                            font.pixelSize: 13
                            clip: true
                            onAccepted: go.submit()

                            Text {
                                visible: pass.text === ""
                                text: "Password"
                                color: Theme.textMuted
                                font.pixelSize: 13
                            }
                        }

                        BarButton {
                            id: go
                            width: 56
                            height: 22
                            cornerRadius: 4
                            anchors {
                                right: parent.right
                                rightMargin: 4
                                verticalCenter: parent.verticalCenter
                            }
                            function submit() {
                                if (pass.text !== "") {
                                    root.join(net.modelData, pass.text);
                                    pass.text = "";
                                    net.askPassword = false;
                                }
                            }
                            onClicked: submit()
                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: Theme.accent
                                font.pixelSize: 11
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }
    }
}
