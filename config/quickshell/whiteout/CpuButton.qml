// An engine that slowly turns red as the CPU works harder. Hover for CPU, memory and temperature.
import QtQuick

BarButton {
    id: root

    width: 32
    height: 26

    // The color follows the load smoothly (it takes about a second), so it glows up and cools down
    // instead of flickering with every spike.
    property real shown: SystemStats.cpu
    Behavior on shown {
        NumberAnimation { duration: 1000; easing.type: Easing.OutCubic }
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    readonly property color tint: shown < 0.5
        ? mix(Theme.textMuted, Theme.warning, shown / 0.5)
        : mix(Theme.warning, Theme.danger, Math.min(1, (shown - 0.5) / 0.4))

    // Which engine drawing to use: engineA (side view), engineB (V8 from the front),
    // engineC (piston and crank) or engineD (solid, like the dashboard light).
    property string engine: "engineA"

    Icon {
        anchors.centerIn: parent
        name: root.engine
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
                    { label: "CPU", frac: SystemStats.cpu, text: Math.round(SystemStats.cpu * 100) + "%" },
                    { label: "RAM", frac: SystemStats.ram, text: SystemStats.ramUsedGiB.toFixed(1) + " / " + SystemStats.ramTotalGiB.toFixed(1) + " GB" }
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
                            color: stat.modelData.frac > 0.85 ? Theme.danger : (stat.modelData.frac > 0.6 ? Theme.warning : Theme.accent)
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
                    color: SystemStats.temp > 85 ? Theme.danger : (SystemStats.temp > 70 ? Theme.warning : Theme.text)
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }
    }
}
