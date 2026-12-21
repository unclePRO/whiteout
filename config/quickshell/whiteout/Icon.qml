// Draws one icon in a single color. Pick it by name:
//   Icon { name: "wifi3"; color: Theme.text; size: 18 }
// The drawings are original SVG paths on a 24 x 24 grid (stroke or fill), kept right here so that
// nothing else has to be loaded. Names: wifi0..wifi3, wifiOff, ethernet, lock, speaker0..speaker2,
// speakerMuted, mic, micMuted, bolt, play, pause, next, previous, engineA..engineD.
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
        engineA: [
            { d: "M6 9 h4 v-2 h5 v2 h3 l1.2 2 v6 h-13.2 z" },
            { d: "M11 7 v-2.2 h3 v2.2" },
            { d: "M19.2 12.5 h2.3 v4 h-2.3" },
            { d: "M1.7 14 a1.9 1.9 0 1 0 3.8 0 a1.9 1.9 0 1 0 -3.8 0 z" },
            { d: "M5.5 14 h-1 M3.6 12.1 v-1.4" },
            { d: "M7.5 17.5 l1 2.5 h7 l1 -2.5" },
            { d: "M9 11.5 v3.5 M12 11.5 v3.5 M15 11.5 v3.5" }
        ],
        engineB: [
            { d: "M8.14 17.17 L12.04 14.73 L5.68 4.55 L1.78 6.99 z" },
            { d: "M11.96 14.73 L15.86 17.17 L22.22 6.99 L18.32 4.55 z" },
            { d: "M8.38 14.25 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M6.74 11.62 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M5.1 8.99 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M3.45 6.36 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z", fill: true },
            { d: "M14.32 14.25 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M15.96 11.62 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M17.6 8.99 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z M19.25 6.36 a0.65 0.65 0 1 0 1.3 0 a0.65 0.65 0 1 0 -1.3 0 z", fill: true },
            { d: "M9.4 19 a2.6 2.6 0 1 0 5.2 0 a2.6 2.6 0 1 0 -5.2 0 z" },
            { d: "M11.1 19 a0.9 0.9 0 1 0 1.8 0 a0.9 0.9 0 1 0 -1.8 0 z", fill: true },
            { d: "M10.5 12 h3 v3.2 h-3 z" }
        ],
        engineC: [
            { d: "M6 2.8 v9.2 M18 2.8 v9.2" },
            { d: "M7.8 4.2 h8.4 v6 h-8.4 z" },
            { d: "M7.8 6 h8.4 M7.8 8 h8.4" },
            { d: "M12 10.2 L12 15.2" },
            { d: "M9.6 17.4 a2.4 2.4 0 1 0 4.8 0 a2.4 2.4 0 1 0 -4.8 0 z" },
            { d: "M11.2 17.4 a0.8 0.8 0 1 0 1.6 0 a0.8 0.8 0 1 0 -1.6 0 z", fill: true },
            { d: "M5.5 17.4 h4 M14.5 17.4 h4 M6.5 20.8 h11" }
        ],
        engineD: [
            { d: "M6.6 8.8 h3.6 v-2.6 h5.6 v2.6 h2.6 l1.8 2.4 v7.8 h-13.6 z M9 11.6 h1.3 v4.6 h-1.3 z M11.9 11.6 h1.3 v4.6 h-1.3 z M14.8 11.6 h1.3 v4.6 h-1.3 z", fill: true },
            { d: "M1.6 14.6 a2.3 2.3 0 1 0 4.6 0 a2.3 2.3 0 1 0 -4.6 0 z M3.1 14.6 a0.8 0.8 0 1 0 1.6 0 a0.8 0.8 0 1 0 -1.6 0 z", fill: true },
            { d: "M20.6 12.6 h1.9 v4.6 h-1.9 z", fill: true },
            { d: "M8 20 h9.6 l-0.8 2 h-8 z", fill: true },
            { d: "M11 5 h2.6", o: 1 }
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
