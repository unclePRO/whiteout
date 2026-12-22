// Speaker icon. Scroll on it to change the volume (5% a step), right-click to mute.
// Click for the dropdown: output volume, microphone, and compact media controls.
import Quickshell.Services.Pipewire
import QtQuick

BarButton {
    id: root
    onBar: true

    width: 30
    height: 26
    active: panel.open

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false

    readonly property string speakerName: muted || volume <= 0.001 ? "speakerMuted" : (volume < 0.45 ? "speaker1" : "speaker2")

    // Pipewire only reports audio details for nodes that something is "tracking".
    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function setVolume(v) {
        if (sink && sink.audio) {
            sink.audio.muted = false;
            sink.audio.volume = Math.max(0, Math.min(1, v));
        }
    }

    Icon {
        anchors.centerIn: parent
        size: 18
        color: root.muted ? Theme.barMuted : Theme.barText
        name: root.speakerName
    }

    onClicked: panel.open = !panel.open
    onRightClicked: {
        if (sink && sink.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.setVolume(root.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
    }

    DropPanel {
        id: panel
        anchor.item: root
        panelWidth: 300

        Column {
            width: parent.width
            spacing: 10

            Text {
                text: "Sound"
                color: Theme.text
                font.pixelSize: 14
                font.bold: true
            }

            // output
            Item {
                width: parent.width
                height: 28

                BarButton {
                    id: muteBtn
                    width: 28
                    height: 28
                    cornerRadius: 6
                    onClicked: root.onRightClicked()
                    Icon {
                        anchors.centerIn: parent
                        size: 17
                        color: root.muted ? Theme.textMuted : Theme.text
                        name: root.speakerName
                    }
                }

                Slider {
                    anchors {
                        left: muteBtn.right
                        leftMargin: 8
                        right: pct.left
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    value: root.volume
                    maximum: 1
                    dimmed: root.muted
                    onMoved: v => root.setVolume(v)
                }

                Text {
                    id: pct
                    width: 34
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.volume * 100) + "%"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
            }

            Text {
                visible: root.sink !== null
                width: parent.width
                elide: Text.ElideRight
                text: root.sink ? (root.sink.description || root.sink.name) : ""
                color: Theme.textMuted
                font.pixelSize: 11
            }

            // microphone
            Item {
                visible: root.source !== null
                width: parent.width
                height: 28

                BarButton {
                    id: micBtn
                    width: 28
                    height: 28
                    cornerRadius: 6
                    onClicked: {
                        if (root.source && root.source.audio)
                            root.source.audio.muted = !root.source.audio.muted;
                    }
                    Icon {
                        anchors.centerIn: parent
                        size: 17
                        color: root.micMuted ? Theme.textMuted : Theme.text
                        name: root.micMuted ? "micMuted" : "mic"
                    }
                }

                Slider {
                    anchors {
                        left: micBtn.right
                        leftMargin: 8
                        right: micPct.left
                        rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    value: root.source && root.source.audio ? root.source.audio.volume : 0
                    maximum: 1
                    dimmed: root.micMuted
                    onMoved: v => {
                        if (root.source && root.source.audio)
                            root.source.audio.volume = v;
                    }
                }

                Text {
                    id: micPct
                    width: 34
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignRight
                    text: Math.round((root.source && root.source.audio ? root.source.audio.volume : 0) * 100) + "%"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
            }

            Rectangle {
                visible: media.visible
                width: parent.width
                height: 1
                color: Theme.border
            }

            MediaControls {
                id: media
                width: parent.width
            }
        }
    }
}
