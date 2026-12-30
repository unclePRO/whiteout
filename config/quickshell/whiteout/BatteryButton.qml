// Battery icon with a fill level (and a bolt while charging). It hides itself on a desktop.
// Click for the percentage, time left, health, the screen brightness, the power mode and "Keep awake".
// A dot on the icon means that the computer is kept awake.
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

BarButton {
    id: root
    onBar: true

    readonly property var bat: UPower.displayDevice
    readonly property bool present: bat !== null && bat.isPresent && bat.type === UPowerDeviceType.Battery
    readonly property real level: present ? bat.percentage : 0
    readonly property bool charging: present && (bat.state === UPowerDeviceState.Charging || bat.state === UPowerDeviceState.FullyCharged)
    readonly property bool low: present && !charging && level <= 0.15

    visible: present
    width: present ? 34 : 0
    height: 26
    active: panel.open

    readonly property color tint: low ? Theme.barDanger : (charging ? Theme.barSuccess : Theme.barText)

    function fmt(seconds) {
        if (!seconds || seconds <= 0)
            return "";
        const h = Math.floor(seconds / 3600);
        const m = Math.round((seconds % 3600) / 60);
        return h > 0 ? h + " h " + m + " min" : m + " min";
    }

    // the battery, drawn as shapes so the fill can grow
    Item {
        anchors.centerIn: parent
        width: 22
        height: 12

        Rectangle {
            id: shell
            width: 20
            height: 12
            radius: 3
            color: "transparent"
            border.width: 1.5
            border.color: root.tint
        }
        Rectangle {
            x: 20.5
            y: 4
            width: 2
            height: 4
            radius: 1
            color: root.tint
        }
        Rectangle {
            x: 2.5
            y: 2.5
            height: 7
            radius: 1.5
            width: Math.max(2, 15 * root.level)
            color: root.tint
            Behavior on width {
                NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
            }
        }
        Icon {
            visible: root.charging
            anchors.centerIn: shell
            size: 11
            name: "bolt"
            // dark bolt on the filled part, readable on both modes
            color: Theme.barBottom
        }
    }

    Rectangle {
        visible: keepAwake.running
        width: 6
        height: 6
        radius: 3
        x: parent.width - 7
        y: 2
        color: Theme.barAccent
    }

    // ---- keep awake: no dimming, no lock, no sleep while this runs. It reads from the bar, so it ends when the bar ends.
    Process {
        id: keepAwake
        command: [Quickshell.env("HOME") + "/.local/bin/whiteout-sleep", "hold"]
        stdinEnabled: true
    }

    // ---- screen brightness (hidden when brightnessctl finds no backlight, e.g. on a desktop)
    property real brightness: 0.5
    property bool hasBrightness: false

    Process {
        id: readBrightness
        running: true
        command: ["brightnessctl", "-e4", "-n2", "-m"]    // the same curve as whiteout-osd, so the menu and the popup agree
        stdout: StdioCollector {
            onStreamFinished: {
                // one line: device,class,current,percent%,max
                const f = text.trim().split(",");
                if (f.length >= 5 && !isNaN(parseInt(f[3]))) {
                    root.hasBrightness = true;
                    root.brightness = parseInt(f[3]) / 100;
                }
            }
        }
    }

    // while the slider moves, send the new value at most about 12 times a second
    Timer {
        id: sendBrightness
        interval: 80
        onTriggered: Quickshell.execDetached(["brightnessctl", "-e4", "-n2", "set", Math.max(1, Math.round(root.brightness * 100)) + "%"])
    }

    onClicked: {
        panel.open = !panel.open;
        if (panel.open)
            readBrightness.running = true;
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 260

        Column {
            width: parent.width
            spacing: 8

            Row {
                spacing: 10
                Text {
                    text: Math.round(root.level * 100) + "%"
                    color: root.low ? Theme.danger : (root.charging ? Theme.success : Theme.text)
                    font.pixelSize: 26
                    font.bold: true
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: {
                            if (!root.present)
                                return "";
                            switch (root.bat.state) {
                            case UPowerDeviceState.Charging: return "Charging";
                            case UPowerDeviceState.FullyCharged: return "Fully charged";
                            case UPowerDeviceState.Discharging: return "On battery";
                            default: return "Not charging";
                            }
                        }
                        color: Theme.text
                        font.pixelSize: 13
                    }
                    Text {
                        readonly property string t: root.present ? root.fmt(root.charging ? root.bat.timeToFull : root.bat.timeToEmpty) : ""
                        visible: t !== ""
                        text: t + (root.charging ? " until full" : " left")
                        color: Theme.textMuted
                        font.pixelSize: 12
                    }
                }
            }

            Item {
                width: parent.width
                height: 16
                visible: root.present && root.bat.healthSupported
                Text {
                    text: "Battery health"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
                Text {
                    anchors.right: parent.right
                    text: root.present ? Math.round(root.bat.healthPercentage) + "%" : ""
                    color: Theme.text
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            Item {
                visible: root.hasBrightness
                width: parent.width
                height: 26

                Icon {
                    id: sunIcon
                    anchors {
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                    }
                    name: "sun"
                    size: 16
                    color: Theme.text
                }

                Slider {
                    anchors {
                        left: sunIcon.right
                        leftMargin: 10
                        right: brightPct.left
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    value: root.brightness
                    maximum: 1
                    onMoved: v => {
                        root.brightness = Math.max(0.01, v);
                        sendBrightness.restart();
                    }
                }

                Text {
                    id: brightPct
                    width: 34
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.brightness * 100) + "%"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
            }

            Rectangle {
                visible: modes.visible
                width: parent.width
                height: 1
                color: Theme.border
            }

            // power mode (needs power-profiles-daemon, which Fedora installs by default)
            Column {
                id: modes
                width: parent.width
                spacing: 6
                visible: PowerProfiles.hasPerformanceProfile || PowerProfiles.profile !== undefined

                Text {
                    text: "Power mode"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }

                // equal-width buttons with just an icon each (leaf = saver, scale = balanced, gauge = performance)
                Row {
                    id: modeRow
                    width: parent.width
                    spacing: 6
                    readonly property int count: PowerProfiles.hasPerformanceProfile ? 3 : 2

                    Repeater {
                        model: [
                            { icon: "leaf", value: PowerProfile.PowerSaver },
                            { icon: "scale", value: PowerProfile.Balanced },
                            { icon: "gauge", value: PowerProfile.Performance }
                        ]

                        delegate: BarButton {
                            id: mode
                            required property var modelData
                            readonly property bool usable: modelData.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                            width: usable ? (modeRow.width - modeRow.spacing * (modeRow.count - 1)) / modeRow.count : 0
                            height: 42
                            cornerRadius: 8
                            active: PowerProfiles.profile === modelData.value
                            visible: usable
                            onClicked: PowerProfiles.profile = modelData.value

                            Rectangle {
                                anchors.fill: parent
                                radius: 8
                                color: "transparent"
                                border.width: mode.active ? 1 : 0
                                border.color: Theme.accent
                            }

                            Icon {
                                anchors.centerIn: parent
                                size: 22
                                name: mode.modelData.icon
                                color: mode.active ? Theme.accent : Theme.textMuted
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.border
            }

            Item {
                width: parent.width
                height: 26

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: keepAwake.running = !keepAwake.running
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Keep awake"
                    color: Theme.text
                    font.pixelSize: 13
                }

                Rectangle {
                    width: 34
                    height: 18
                    radius: 9
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    color: keepAwake.running ? Theme.accent : Theme.border
                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }

                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        y: 2
                        x: keepAwake.running ? parent.width - width - 2 : 2
                        color: keepAwake.running ? Theme.accentContrast : Theme.textMuted
                        Behavior on x {
                            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }
    }
}
