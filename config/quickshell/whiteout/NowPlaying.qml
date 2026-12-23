// The song that is playing: cover, title and artist, right of the workspaces.
// Hover it and the words make room for three bare buttons: previous, play / pause, next.
// Click the empty space beside the buttons and the song comes down out of the bar as a card, with its time and a progress
// bar. Click there again, or anywhere else, to close it.
// It works with every player that speaks MPRIS: Spotify, a browser tab, mpv...
//
// Nothing playing = nothing here. After a pause it stays for a moment, so you can press play again.
//
// "reveal" goes from 0 (the words) to 1 (the buttons), "stretch" from 0 (the card is up in the bar) to 1 (open).
// The card is a popup, because the bar's own window ends below the bar.
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import QtQuick

Item {
    id: root

    property var barWindow: null            // the bar, so its buttons keep working while the card is open
    property real maxWidth: 250             // Bar.qml gives less when the workspaces need the room
    readonly property int fullWidth: 250
    readonly property int hoverPad: 8       // the mouse area is this much wider than what you see, on each side
    readonly property int faceTop: 2        // the small version is 26 px high in the 30 px bar
    readonly property int cardTop: Theme.barHeight + 8
    readonly property int cardHeight: 100
    readonly property int pauseStay: 20000  // ms it stays after a pause

    // ---- which player ----
    // (playerctld only repeats another player, so it would show up twice)
    readonly property var players: (Mpris.players ? Array.from(Mpris.players.values) : []).filter(p => p && !String(p.dbusName).includes("playerctld"))
    readonly property var playing: players.filter(p => p.isPlaying && p.trackTitle)
    property var player: null

    onPlayersChanged: pick()
    onPlayingChanged: pick()
    Component.onCompleted: pick()

    function pick() {
        if (playing.length > 0) {
            stay.stop();
            if (!playing.includes(player))  // stay with the current one while it plays
                player = playing[0];
        } else if (player && players.includes(player)) {
            if (!stay.running)
                stay.restart();
        } else {
            stay.stop();
            player = null;
        }
    }

    Timer {
        id: stay
        interval: root.pauseStay
        onTriggered: {
            if (root.open || root.hovering)
                restart();                  // not while you are using it
            else
                root.player = null;
        }
    }

    // Kept after the player is gone, so the words do not vanish before the widget has closed.
    property string title: ""
    property string artist: ""
    property string art: ""
    readonly property string nowTitle: player ? player.trackTitle : ""
    readonly property string nowArtist: player ? player.trackArtist : ""
    readonly property string nowArt: player ? player.trackArtUrl : ""
    onNowTitleChanged: if (nowTitle) title = nowTitle
    onNowArtistChanged: if (player) artist = nowArtist
    onNowArtChanged: if (player) art = nowArt

    // ---- time (seconds) ----
    property real position: 0
    readonly property real length: player && player.lengthSupported ? player.length : 0
    // a live stream has no end, or an absurd one
    readonly property bool timed: player !== null && player.positionSupported && length > 1 && length < 360000

    function readTime() {
        if (player && player.positionSupported && !seek.pressed)
            position = player.position;     // always the current one, but it does not announce changes by itself
    }
    onPlayerChanged: readTime()

    Timer {
        interval: 250
        running: root.open && root.player !== null      // the time is only on the card
        repeat: true
        triggeredOnStart: true
        onTriggered: root.readTime()
    }

    // ---- small version, in the bar ----
    readonly property bool shown: player !== null && maxWidth >= 110
    // The item is the mouse area: the full height of the bar, up to the edge of the screen, and a little wider than the face.
    width: faceWidth > 0 ? faceWidth + 2 * hoverPad : 0
    visible: faceWidth > 0.5
    opacity: shown ? 1 : 0

    property real faceWidth: shown ? Math.min(fullWidth, maxWidth) : 0

    Behavior on faceWidth {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
        NumberAnimation { duration: 200 }
    }

    Item {
        x: root.hoverPad
        y: root.faceTop
        width: root.faceWidth
        height: 26
        clip: true

        NowPlayingFace {
            id: small
            width: Math.max(0, Math.min(root.fullWidth, root.maxWidth))
            height: 26
            source: root
            y: 5 * root.reveal              // the words sink a little and make room for the buttons
            opacity: Math.max(0, 1 - root.reveal * 1.8)
            visible: opacity > 0
        }
    }

    // ---- click beside the buttons: the card ----
    MouseArea {
        anchors.fill: parent
        enabled: root.shown
        cursorShape: Qt.PointingHandCursor
        onClicked: root.open = !root.open
    }

    // ---- the buttons ----
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 3 - 5 * (1 - opacity)
        spacing: 14
        opacity: Math.max(0, (root.reveal - 0.35) / 0.65)
        visible: opacity > 0
        enabled: root.reveal > 0.5

        Repeater {
            model: [
                { icon: "previous", can: "canGoPrevious" },
                { icon: "play", can: "canTogglePlaying" },
                { icon: "next", can: "canGoNext" }
            ]

            delegate: BarButton {
                id: btn
                required property var modelData
                readonly property bool usable: root.player !== null && root.player[modelData.can] === true

                onBar: true
                reachLeft: 7                // no gap between them, so a near miss does not open the card
                reachRight: 7
                width: Math.min(40, (small.width - 28) / 3)
                height: 24
                opacity: usable ? 1 : 0.35

                onClicked: {
                    if (!usable)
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
                    size: btn.modelData.icon === "play" ? 17 : 15
                    color: btn.hovered && btn.usable ? Theme.barAccent : Theme.barText
                    name: btn.modelData.icon === "play" ? (root.player && root.player.isPlaying ? "pause" : "play") : btn.modelData.icon
                }
            }
        }
    }

    // ---- hover: the buttons ----
    property bool hovering: false

    HoverHandler {
        id: pointer
        onHoveredChanged: {
            settle.interval = hovered ? 60 : 160;   // passing over it changes nothing, and leaving it is forgiving
            settle.restart();
        }
    }
    Timer {
        id: settle
        onTriggered: root.hovering = pointer.hovered
    }

    property real reveal: shown && (hovering || open) ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    // ---- the card ----
    property bool open: false
    onShownChanged: if (!shown) open = false

    property real stretch: open ? 1 : 0
    Behavior on stretch {
        NumberAnimation {
            duration: root.open ? 320 : 240
            easing.type: root.open ? Easing.OutCubic : Easing.InCubic
        }
    }

    // A click anywhere but the bar and the card closes it. (The popup's own grab would also block the buttons in the bar.)
    HyprlandFocusGrab {
        windows: [root.barWindow, popup]
        active: root.open
        onCleared: root.open = false
    }

    PopupWindow {
        id: popup

        anchor.item: root
        anchor.edges: Edges.Top | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        grabFocus: false
        color: "transparent"
        visible: root.open || root.stretch > 0
        implicitWidth: root.fullWidth + 2 * root.hoverPad
        implicitHeight: root.cardTop + root.cardHeight + root.hoverPad
        // The part over the bar lets the mouse through to the buttons.
        mask: Region {
            item: below
        }

        // Everything below the bar. It clips, so the card really comes out from under the bar's edge.
        Item {
            id: below
            y: Theme.barHeight
            width: parent.width
            height: parent.height - y
            clip: true

            NowPlayingFace {
                id: card
                x: root.hoverPad
                y: root.faceTop + (root.cardTop - root.faceTop) * root.stretch - below.y
                width: small.width + (root.fullWidth - small.width) * root.stretch
                height: 26 + (root.cardHeight - 26) * root.stretch
                source: root
                stretch: root.stretch
                solid: true

                // Click or drag on the time line to jump there.
                MouseArea {
                    id: seek
                    x: card.lineX
                    y: card.lineY - 7
                    width: card.lineWidth
                    height: 16
                    enabled: root.stretch > 0.9 && root.timed && root.player.canSeek
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function jump(mx) {
                        root.position = Math.max(0, Math.min(1, mx / width)) * root.length;
                    }
                    onPressed: mouse => jump(mouse.x)
                    onPositionChanged: mouse => jump(mouse.x)
                    onReleased: mouse => {
                        jump(mouse.x);
                        if (root.player)
                            root.player.position = root.position;
                    }
                }
            }
        }
    }
}
