// Draws one icon in a single color. Pick it by name:
//   Icon { name: "wifi3"; color: Theme.text; size: 18 }
// The drawings are original SVG paths on a 24 x 24 grid (stroke or fill), kept right here so that
// nothing else has to be loaded. Names: wifi0..wifi3, wifiOff, ethernet, lock, speaker0..speaker2,
// speakerMuted, mic, micMuted, bolt, play, pause, next, previous, bluetooth, bluetoothOff, bluetoothLinked, bell, bellOff, sun, moon, chevronDown, chevronUp, chevronLeft, close, check, chipA..chipE.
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
        chipA: [
            { d: "M7.7 5.5 h8.6 a2.2 2.2 0 0 1 2.2 2.2 v8.6 a2.2 2.2 0 0 1 -2.2 2.2 h-8.6 a2.2 2.2 0 0 1 -2.2 -2.2 v-8.6 a2.2 2.2 0 0 1 2.2 -2.2 z" },
            { d: "M10 9.2 h4 a0.8 0.8 0 0 1 0.8 0.8 v4 a0.8 0.8 0 0 1 -0.8 0.8 h-4 a0.8 0.8 0 0 1 -0.8 -0.8 v-4 a0.8 0.8 0 0 1 0.8 -0.8 z" },
            { d: "M8.7 5.5 V2.8 M8.7 18.5 V21.2 M5.5 8.7 H2.8 M18.5 8.7 H21.2 M12 5.5 V2.8 M12 18.5 V21.2 M5.5 12 H2.8 M18.5 12 H21.2 M15.3 5.5 V2.8 M15.3 18.5 V21.2 M5.5 15.3 H2.8 M18.5 15.3 H21.2" }
        ],
        chipB: [
            { d: "M7.7 5.5 h8.6 a2.2 2.2 0 0 1 2.2 2.2 v8.6 a2.2 2.2 0 0 1 -2.2 2.2 h-8.6 a2.2 2.2 0 0 1 -2.2 -2.2 v-8.6 a2.2 2.2 0 0 1 2.2 -2.2 z" },
            { d: "M9.8 9 h4.4 a0.8 0.8 0 0 1 0.8 0.8 v4.4 a0.8 0.8 0 0 1 -0.8 0.8 h-4.4 a0.8 0.8 0 0 1 -0.8 -0.8 v-4.4 a0.8 0.8 0 0 1 0.8 -0.8 z" },
            { d: "M8.4 5.5 V2.8 M8.4 18.5 V21.2 M5.5 8.4 H2.8 M18.5 8.4 H21.2 M10.8 5.5 V2.8 M10.8 18.5 V21.2 M5.5 10.8 H2.8 M18.5 10.8 H21.2 M13.2 5.5 V2.8 M13.2 18.5 V21.2 M5.5 13.2 H2.8 M18.5 13.2 H21.2 M15.6 5.5 V2.8 M15.6 18.5 V21.2 M5.5 15.6 H2.8 M18.5 15.6 H21.2" }
        ],
        chipC: [
            { d: "M7.4 5 h9.2 a2.4 2.4 0 0 1 2.4 2.4 v9.2 a2.4 2.4 0 0 1 -2.4 2.4 h-9.2 a2.4 2.4 0 0 1 -2.4 -2.4 v-9.2 a2.4 2.4 0 0 1 2.4 -2.4 z M9.2 8.4 h5.6 a0.8 0.8 0 0 1 0.8 0.8 v5.6 a0.8 0.8 0 0 1 -0.8 0.8 h-5.6 a0.8 0.8 0 0 1 -0.8 -0.8 v-5.6 a0.8 0.8 0 0 1 0.8 -0.8 z M10.7 10.2 h2.6 a0.5 0.5 0 0 1 0.5 0.5 v2.6 a0.5 0.5 0 0 1 -0.5 0.5 h-2.6 a0.5 0.5 0 0 1 -0.5 -0.5 v-2.6 a0.5 0.5 0 0 1 0.5 -0.5 z", fill: true },
            { d: "M8.1 2 h1.6 v3.2 h-1.6 z M8.1 18.8 h1.6 v3.2 h-1.6 z M2 8.1 v1.6 h3.2 v-1.6 z M18.8 8.1 v1.6 h3.2 v-1.6 z M11.2 2 h1.6 v3.2 h-1.6 z M11.2 18.8 h1.6 v3.2 h-1.6 z M2 11.2 v1.6 h3.2 v-1.6 z M18.8 11.2 v1.6 h3.2 v-1.6 z M14.3 2 h1.6 v3.2 h-1.6 z M14.3 18.8 h1.6 v3.2 h-1.6 z M2 14.3 v1.6 h3.2 v-1.6 z M18.8 14.3 v1.6 h3.2 v-1.6 z", fill: true }
        ],
        chipD: [
            { d: "M8.2 5 h8.6 a2.2 2.2 0 0 1 2.2 2.2 v9.6 a2.2 2.2 0 0 1 -2.2 2.2 h-9.6 a2.2 2.2 0 0 1 -2.2 -2.2 v-8.6 z" },
            { d: "M9.4 8.6 h5.2 a0.8 0.8 0 0 1 0.8 0.8 v5.2 a0.8 0.8 0 0 1 -0.8 0.8 h-5.2 a0.8 0.8 0 0 1 -0.8 -0.8 v-5.2 a0.8 0.8 0 0 1 0.8 -0.8 z" },
            { d: "M9.8 2.3 V8.6 M12 2.3 V8.6 M14.2 2.3 V8.6 M9.8 15.4 V21.7 M12 15.4 V21.7 M14.2 15.4 V21.7 M2.3 9.8 H8.6 M2.3 12 H8.6 M2.3 14.2 H8.6 M15.4 9.8 H21.7 M15.4 12 H21.7 M15.4 14.2 H21.7" },
            { d: "M6.85 7.4 a0.55 0.55 0 1 0 1.1 0 a0.55 0.55 0 1 0 -1.1 0 z", fill: true }
        ],
        chipE: [
            { d: "M7.7 5.5 h8.6 a2.2 2.2 0 0 1 2.2 2.2 v8.6 a2.2 2.2 0 0 1 -2.2 2.2 h-8.6 a2.2 2.2 0 0 1 -2.2 -2.2 v-8.6 a2.2 2.2 0 0 1 2.2 -2.2 z" },
            { d: "M8.7 5.5 V2.8 M8.7 18.5 V21.2 M5.5 8.7 H2.8 M18.5 8.7 H21.2 M12 5.5 V2.8 M12 18.5 V21.2 M5.5 12 H2.8 M18.5 12 H21.2 M15.3 5.5 V2.8 M15.3 18.5 V21.2 M5.5 15.3 H2.8 M18.5 15.3 H21.2" },
            { d: "M8.4 14.6 a3.6 3.6 0 0 1 7.2 0" },
            { d: "M12 14.6 L13.9 11.9" },
            { d: "M11.3 14.6 a0.7 0.7 0 1 0 1.4 0 a0.7 0.7 0 1 0 -1.4 0 z", fill: true }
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
