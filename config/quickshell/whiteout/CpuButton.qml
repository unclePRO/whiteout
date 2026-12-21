// A processor icon that turns yellow, then red, as the CPU load, memory use or temperature climbs. Hover for CPU, memory and temperature.
import QtQuick

BarButton {
    id: root

    width: 32
    height: 26

    // When the icon turns yellow and red. Edit these numbers to taste.
    //   CPU load: yellow from 50%, red from 90% (it fades in gradually before that)
    //   RAM:      yellow at 80%, red at 90%
    //   Temp:     yellow at 85 °C, red at 95 °C
    //             (the Core Ultra 7 255H is rated to 105 °C and slows itself down near there, and a
    //              thin laptop sits in the 80s under a heavy load, so 80 would be yellow all the time)
    readonly property real cpuWarn: 0.50
    readonly property real cpuCrit: 0.90
    readonly property real ramWarn: 0.80
    readonly property real ramCrit: 0.90
    readonly property real tempWarn: 85
    readonly property real tempCrit: 95

    // How worried to be about a value, from 0 (calm) through 0.5 (yellow) to 1 (red).
    function severity(v, calm, warn, crit) {
        if (v <= calm)
            return 0;
        if (v < warn)
            return 0.5 * (v - calm) / (warn - calm);
        return 0.5 + 0.5 * Math.min(1, (v - warn) / (crit - warn));
    }

    // The icon shows whichever of the three is worst. The value eases over about a second, so it
    // glows up and cools down instead of flickering with every spike.
    property real worst: Math.max(
        severity(SystemStats.cpu, 0, cpuWarn, cpuCrit),
        severity(SystemStats.ram, ramWarn - 0.1, ramWarn, ramCrit),
        SystemStats.temp >= 0 ? severity(SystemStats.temp, tempWarn - 15, tempWarn, tempCrit) : 0)
    Behavior on worst {
        NumberAnimation { duration: 1000; easing.type: Easing.OutCubic }
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    readonly property color tint: worst < 0.5
        ? mix(Theme.textMuted, Theme.warning, worst / 0.5)
        : mix(Theme.warning, Theme.danger, (worst - 0.5) / 0.5)

    // Which processor drawing to use: chipA (3 pins a side), chipB (4 pins a side), chipC (solid),
    // chipD (circuit traces) or chipE (with a little gauge).
    property string chip: "chipA"

    Icon {
        anchors.centerIn: parent
        name: root.chip
        size: 20
        color: root.tint
    }

    DropPanel {
        anchor.item: root
        open: root.hovered
        hoverOnly: true
        panelWidth: 200

        Column {
            width: parent.width
            spacing: 8

            Repeater {
                model: [
                    { label: "CPU", frac: SystemStats.cpu, warn: root.cpuWarn + 0.1, crit: root.cpuCrit, text: Math.round(SystemStats.cpu * 100) + "%" },
                    { label: "RAM", frac: SystemStats.ram, warn: root.ramWarn, crit: root.ramCrit, text: SystemStats.ramUsedGiB.toFixed(1) + " / " + SystemStats.ramTotalGiB.toFixed(1) + " GB" }
                ]

                delegate: Column {
                    id: stat
                    required property var modelData
                    width: parent.width
                    spacing: 3

                    Item {
                        width: parent.width
                        height: 16
                        Text {
                            text: stat.modelData.label
                            color: Theme.textMuted
                            font.pixelSize: 12
                        }
                        Text {
                            anchors.right: parent.right
                            text: stat.modelData.text
                            color: Theme.text
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 4
                        radius: 2
                        color: Theme.border
                        Rectangle {
                            width: parent.width * Math.max(0, Math.min(1, stat.modelData.frac))
                            height: parent.height
                            radius: 2
                            color: stat.modelData.frac >= stat.modelData.crit ? Theme.danger : (stat.modelData.frac >= stat.modelData.warn ? Theme.warning : Theme.accent)
                            Behavior on width {
                                NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 16
                visible: SystemStats.temp >= 0
                Text {
                    text: "Temperature"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
                Text {
                    anchors.right: parent.right
                    text: Math.round(SystemStats.temp) + " °C"
                    color: SystemStats.temp >= root.tempCrit ? Theme.danger : (SystemStats.temp >= root.tempWarn ? Theme.warning : Theme.text)
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }
    }
}
