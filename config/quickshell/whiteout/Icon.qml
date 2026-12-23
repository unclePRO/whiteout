// Draws one icon in a single color. Pick it by name:
//   Icon { name: "wifi3"; color: Theme.text; size: 18 }
// The drawings are original SVG paths on a 24 x 24 grid (stroke or fill), kept right here so that
// nothing else has to be loaded. Names: wifi0..wifi3, wifiOff, ethernet, lock, speaker0..speaker2,
// speakerMuted, mic, micMuted, bolt, play, pause, next, previous, bluetooth, bluetoothOff, bluetoothLinked, bell, bellOff, sun, moon, chevronDown, chevronUp, chevronLeft, close, check, plus, trash, chevronRight, leaf, scale, gauge, chip,
// power, restart, logout, rockhopper, rockhopperGlow, note.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property string name: ""
    property color color: Theme.text
    property real size: 18
    property real strokeWidth: 1.7

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    readonly property var library: ({
        wifi0: [
            { d: "M9.1 16.4 Q12 14 14.9 16.4", o: 0.25 },
            { d: "M5.8 12.9 Q12 7.8 18.2 12.9", o: 0.25 },
            { d: "M2.5 9.2 Q12 1.5 21.5 9.2", o: 0.25 },
            { d: "M12 18 a1.4 1.4 0 1 0 0.001 0 z", fill: true }
        ],
        wifi1: [
            { d: "M9.1 16.4 Q12 14 14.9 16.4", o: 1 },
            { d: "M5.8 12.9 Q12 7.8 18.2 12.9", o: 0.25 },
            { d: "M2.5 9.2 Q12 1.5 21.5 9.2", o: 0.25 },
            { d: "M12 18 a1.4 1.4 0 1 0 0.001 0 z", fill: true }
        ],
        wifi2: [
            { d: "M9.1 16.4 Q12 14 14.9 16.4", o: 1 },
            { d: "M5.8 12.9 Q12 7.8 18.2 12.9", o: 1 },
            { d: "M2.5 9.2 Q12 1.5 21.5 9.2", o: 0.25 },
            { d: "M12 18 a1.4 1.4 0 1 0 0.001 0 z", fill: true }
        ],
        wifi3: [
            { d: "M9.1 16.4 Q12 14 14.9 16.4", o: 1 },
            { d: "M5.8 12.9 Q12 7.8 18.2 12.9", o: 1 },
            { d: "M2.5 9.2 Q12 1.5 21.5 9.2", o: 1 },
            { d: "M12 18 a1.4 1.4 0 1 0 0.001 0 z", fill: true }
        ],
        wifiOff: [
            { d: "M9.1 16.4 Q12 14 14.9 16.4", o: 0.25 },
            { d: "M5.8 12.9 Q12 7.8 18.2 12.9", o: 0.25 },
            { d: "M2.5 9.2 Q12 1.5 21.5 9.2", o: 0.25 },
            { d: "M12 18 a1.4 1.4 0 1 0 0.001 0 z", fill: true, o: 0.4 },
            { d: "M4 4 L20 20" }
        ],
        ethernet: [
            { d: "M4.5 6.5 h15 v8 h-3.5 v3 h-8 v-3 h-3.5 z" },
            { d: "M9 9.5 v2.5 M12 9.5 v2.5 M15 9.5 v2.5" }
        ],
        lock: [
            { d: "M7 11 h10 v8 h-10 z" },
            { d: "M9 11 v-2.5 a3 3 0 0 1 6 0 v2.5" }
        ],
        speaker0: [
            { d: "M3.5 9.5 h3.5 l5 -4 v13 l-5 -4 h-3.5 z" }
        ],
        speaker1: [
            { d: "M3.5 9.5 h3.5 l5 -4 v13 l-5 -4 h-3.5 z" },
            { d: "M15.5 9.2 Q17.6 12 15.5 14.8" }
        ],
        speaker2: [
            { d: "M3.5 9.5 h3.5 l5 -4 v13 l-5 -4 h-3.5 z" },
            { d: "M15.5 9.2 Q17.6 12 15.5 14.8" },
            { d: "M18.3 6.4 Q22 12 18.3 17.6" }
        ],
        speakerMuted: [
            { d: "M3.5 9.5 h3.5 l5 -4 v13 l-5 -4 h-3.5 z" },
            { d: "M16 9.5 l5 5 M21 9.5 l-5 5" }
        ],
        mic: [
            { d: "M12 3.5 a3 3 0 0 1 3 3 v5 a3 3 0 0 1 -6 0 v-5 a3 3 0 0 1 3 -3 z" },
            { d: "M6.5 11 a5.5 5.5 0 0 0 11 0" },
            { d: "M12 16.5 v4 M9 20.5 h6" }
        ],
        micMuted: [
            { d: "M12 3.5 a3 3 0 0 1 3 3 v5 a3 3 0 0 1 -6 0 v-5 a3 3 0 0 1 3 -3 z", o: 0.45 },
            { d: "M6.5 11 a5.5 5.5 0 0 0 11 0", o: 0.45 },
            { d: "M12 16.5 v4 M9 20.5 h6", o: 0.45 },
            { d: "M4 4 L20 20" }
        ],
        bolt: [
            { d: "M13.2 3.5 L6.5 13 h4.6 l-0.8 7.5 L17 11 h-4.6 z", fill: true }
        ],
        play: [
            { d: "M8 5.5 v13 l11 -6.5 z", fill: true }
        ],
        pause: [
            { d: "M7 5 h3.5 v14 h-3.5 z M13.5 5 h3.5 v14 h-3.5 z", fill: true }
        ],
        next: [
            { d: "M6 5.5 v13 l9 -6.5 z", fill: true },
            { d: "M18 5.5 v13" }
        ],
        previous: [
            { d: "M18 5.5 v13 l-9 -6.5 z", fill: true },
            { d: "M6 5.5 v13" }
        ],
        bluetooth: [
            { d: "M7 7.5 L17 16.5 L12 21 V3 L17 7.5 L7 16.5" }
        ],
        bluetoothOff: [
            { d: "M7 7.5 L17 16.5 L12 21 V3 L17 7.5 L7 16.5", o: 0.45 },
            { d: "M4 4 L20 20" }
        ],
        bluetoothLinked: [
            { d: "M7 7.5 L17 16.5 L12 21 V3 L17 7.5 L7 16.5" },
            { d: "M3.3 12 h0.02 M20.7 12 h0.02" }
        ],
        bell: [
            { d: "M6 16.2 V11 a6 6 0 0 1 12 0 v5.2 l1.6 2 h-15.2 z" },
            { d: "M10 20.6 a2 2 0 0 0 4 0" }
        ],
        bellOff: [
            { d: "M6 16.2 V11 a6 6 0 0 1 12 0 v5.2 l1.6 2 h-15.2 z", o: 0.45 },
            { d: "M10 20.6 a2 2 0 0 0 4 0", o: 0.45 },
            { d: "M4 4 L20 20" }
        ],
        sun: [
            { d: "M7.8 12 a4.2 4.2 0 1 0 8.4 0 a4.2 4.2 0 1 0 -8.4 0 z" },
            { d: "M12 2.8 v2.4 M12 18.8 v2.4 M2.8 12 h2.4 M18.8 12 h2.4 M5.5 5.5 l1.7 1.7 M16.8 16.8 l1.7 1.7 M18.5 5.5 l-1.7 1.7 M7.2 16.8 l-1.7 1.7" }
        ],
        moon: [
            { d: "M19.6 14.4 A8 8 0 1 1 9.6 4.4 A6.4 6.4 0 0 0 19.6 14.4 z" }
        ],
        chevronDown: [
            { d: "M6 9.5 l6 6 l6 -6" }
        ],
        chevronUp: [
            { d: "M6 14.5 l6 -6 l6 6" }
        ],
        chevronLeft: [
            { d: "M14.5 6 l-6 6 l6 6" }
        ],
        close: [
            { d: "M6.5 6.5 l11 11 M17.5 6.5 l-11 11" }
        ],
        check: [
            { d: "M5.5 12.5 l4.5 4.5 l8.5 -9.5" }
        ],
        plus: [
            { d: "M12 5 V19 M5 12 H19" }
        ],
        trash: [
            { d: "M5 7 H19 M9.5 7 V5 H14.5 V7 M7 7 L8 19 H16 L17 7 M10.5 11 V15.5 M13.5 11 V15.5" }
        ],
        chevronRight: [
            { d: "M9 5.5 L15.5 12 L9 18.5" }
        ],
        leaf: [
            { d: "M5 19 C5 9.5 10.5 5 19.5 4.5 C19.5 13.5 15 19 7.5 19 M5 19 L12 12" }
        ],
        scale: [
            { d: "M12 4.5 V19.5 M7.5 19.5 H16.5 M4.5 7.5 H19.5 M7 7.5 L4 14 H10 Z M17 7.5 L14 14 H20 Z" }
        ],
        gauge: [
            { d: "M3.8 17.5 A8.2 8.2 0 1 1 20.2 17.5" },
            { d: "M12 17.5 L16.5 10" },
            { d: "M10.8 17.5 a1.2 1.2 0 1 0 2.4 0 a1.2 1.2 0 1 0 -2.4 0 z", fill: true }
        ],
        // The Whiteout logo in the bar: a rockhopper penguin. Its spiked brows and beak are a second icon, so they can
        // glow in the accent color.
        rockhopper: [
            { d: "M12 1.2 C15.8 1.2 18.6 2.8 19.9 4 L17 5.2 L12 8.6 L7 5.2 L4.1 4 C5.4 2.8 8.2 1.2 12 1.2 Z", fill: true },
            { d: "M12.9 12.6 L17.8 10.8 L21.4 11.4 C21.4 18.2 17.8 23.4 11.8 23.4 L11.8 21.2 L14.4 16 Z M14.4 13.6 L18.8 12.2 L18 14.8 L15.6 15.6 Z", fill: true },
            { d: "M 11.1 12.6 L 6.2 10.8 L 2.6 11.4 C 2.6 18.2 6.2 23.4 12.2 23.4 L 12.2 21.2 L 9.6 16 Z M 9.6 13.6 L 5.2 12.2 L 6 14.8 L 8.4 15.6 Z", fill: true }
        ],
        rockhopperGlow: [
            { d: "M12.8 9.4 L17.4 6 L23.9 1.2 L21.2 5.4 L24 6 L20.4 8 L22.8 10 L17.8 9.3 L14.2 11 Z M11.2 9.4 L6.6 6 L0.1 1.2 L2.8 5.4 L0 6 L3.6 8 L1.2 10 L6.2 9.3 L9.8 11 Z M12 11.6 L13.4 15.4 L12 19.4 L10.6 15.4 Z", fill: true }
        ],
        note: [
            { d: "M9.2 17.6 V5.6 L18.8 3.6 V15.6" },
            { d: "M9.2 17.6 a2.7 2.2 0 1 1 -5.4 0 a2.7 2.2 0 1 1 5.4 0 z", fill: true },
            { d: "M18.8 15.6 a2.7 2.2 0 1 1 -5.4 0 a2.7 2.2 0 1 1 5.4 0 z", fill: true }
        ],
        power: [
            { d: "M12 3.5 V11.5" },
            { d: "M7.2 6.6 A7.6 7.6 0 1 0 16.8 6.6" }
        ],
        restart: [
            { d: "M19.3 12.8 A7.4 7.4 0 1 1 16.9 6.7 L19.4 9" },
            { d: "M19.6 4.6 V9.2 H15" }
        ],
        logout: [
            { d: "M10.5 4.5 H6 a1.5 1.5 0 0 0 -1.5 1.5 V18 a1.5 1.5 0 0 0 1.5 1.5 H10.5" },
            { d: "M10 12 H20 M16 8 L20 12 L16 16" }
        ],
        chip: [
            { d: "M7.7 5.5 h8.6 a2.2 2.2 0 0 1 2.2 2.2 v8.6 a2.2 2.2 0 0 1 -2.2 2.2 h-8.6 a2.2 2.2 0 0 1 -2.2 -2.2 v-8.6 a2.2 2.2 0 0 1 2.2 -2.2 z" },
            { d: "M10 9.2 h4 a0.8 0.8 0 0 1 0.8 0.8 v4 a0.8 0.8 0 0 1 -0.8 0.8 h-4 a0.8 0.8 0 0 1 -0.8 -0.8 v-4 a0.8 0.8 0 0 1 0.8 -0.8 z" },
            { d: "M8.7 5.5 V2.8 M8.7 18.5 V21.2 M5.5 8.7 H2.8 M18.5 8.7 H21.2 M12 5.5 V2.8 M12 18.5 V21.2 M5.5 12 H2.8 M18.5 12 H21.2 M15.3 5.5 V2.8 M15.3 18.5 V21.2 M5.5 15.3 H2.8 M18.5 15.3 H21.2" }
        ]
    })

    readonly property var paths: library[name] !== undefined ? library[name] : []

    Repeater {
        model: root.paths

        delegate: Shape {
            required property var modelData

            anchors.centerIn: parent
            width: 24
            height: 24
            scale: root.size / 24
            opacity: modelData.o !== undefined ? modelData.o : 1
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: modelData.fill ? "transparent" : root.color
                fillColor: modelData.fill ? root.color : "transparent"
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                fillRule: ShapePath.OddEvenFill

                PathSvg {
                    path: modelData.d
                }
            }
        }
    }
}
