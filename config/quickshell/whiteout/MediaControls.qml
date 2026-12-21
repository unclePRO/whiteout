// A compact media player: track, artist and previous / play-pause / next. It controls whatever player
// is playing (Spotify, a browser tab, mpv...) through MPRIS, and hides itself when nothing is open.
import Quickshell.Services.Mpris
import QtQuick

Column {
    id: root

    readonly property var players: Mpris.players ? Array.from(Mpris.players.values) : []
    readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null

    visible: player !== null
    spacing: 6

    Text {
        width: parent.width
        elide: Text.ElideRight
        text: root.player ? (root.player.trackTitle || root.player.identity) : ""
        color: Theme.text
        font.pixelSize: 13
        font.bold: true
    }

    Text {
        width: parent.width
        elide: Text.ElideRight
        visible: text !== ""
        text: root.player ? root.player.trackArtist : ""
        color: Theme.textMuted
        font.pixelSize: 12
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10

        Repeater {
            model: [
                { icon: "previous", can: "canGoPrevious" },
                { icon: "play", can: "canTogglePlaying" },
                { icon: "next", can: "canGoNext" }
            ]

            delegate: BarButton {
                id: btn
                required property var modelData
                width: 34
                height: 28
                cornerRadius: 6
                opacity: root.player && root.player[modelData.can] ? 1 : 0.35

                onClicked: {
                    if (!root.player)
                        return;
                    if (modelData.icon === "previous")
                        root.player.previous();
                    else if (modelData.icon === "next")
                        root.player.next();
                    else
                        root.player.togglePlaying();
                }

                Icon {
                    anchors.centerIn: parent
                    size: 16
                    color: Theme.text
                    name: btn.modelData.icon === "play" ? (root.player && root.player.isPlaying ? "pause" : "play") : btn.modelData.icon
                }
            }
        }
    }
}
