// What the song widget looks like, from small in the bar (stretch 0) to the open card (stretch 1). Everything in it has two places and glides
// between them. NowPlaying.qml moves it down and has the logic and the buttons.
import Quickshell.Widgets
import QtQuick

Item {
    id: root

    required property var source        // the NowPlaying item: title, artist, art, position, length, timed, player
    property real stretch: 0
    property bool solid: false          // the card floats over windows, so it needs a real pane behind it

    readonly property real lineX: mix(8, 12)
    readonly property real lineY: mix(24, 74)
    readonly property real lineWidth: width - 2 * lineX

    function mix(a, b) {
        return a + (b - a) * stretch;
    }

    function edge(share) {
        return Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, share);
    }

    function clock(s) {
        s = Math.max(0, Math.floor(s));
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), two = n => (n < 10 ? "0" : "") + n;
        return (h > 0 ? h + ":" + two(m) : m) + ":" + two(s % 60);
    }

    // The pane, only for the card, in the bar's own colours. In the bar there is none: cover and words sit right on the bar.
    Rectangle {
        anchors.fill: parent
        visible: root.solid
        opacity: Math.min(1, root.stretch * 25)
        radius: pane.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(Theme.barTop.r, Theme.barTop.g, Theme.barTop.b, 0.98) }
            GradientStop { position: 1.0; color: Qt.rgba(Theme.barBottom.r, Theme.barBottom.g, Theme.barBottom.b, 0.93) }
        }
    }

    Rectangle {
        id: pane
        anchors.fill: parent
        visible: root.solid
        radius: root.mix(Theme.radius, 12)
        color: "transparent"
        border.width: 1
        border.color: root.edge(root.mix(0.10, 0.24))
    }

    // ---- cover ----
    ClippingRectangle {
        id: cover
        x: root.mix(4, 12)
        y: root.mix(3, 12)
        width: root.mix(20, 50)
        height: width
        radius: root.mix(4, 7)
        color: root.edge(0.10)

        Icon {
            anchors.centerIn: parent
            visible: picture.status !== Image.Ready
            name: "note"
            size: cover.width * 0.66
            color: Theme.barAccent
        }

        Image {
            id: picture
            anchors.fill: parent
            source: root.source.art
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 128           // sharp at the large size, and no huge picture in memory
            visible: status === Image.Ready
        }
    }

    // ---- title and artist ----
    Column {
        x: cover.x + cover.width + root.mix(8, 12)
        y: root.mix(1, 19)
        // the words grow a little by scaling, which is smooth; changing the font size would make them jump
        scale: root.mix(1, 1.18)
        transformOrigin: Item.TopLeft
        width: (root.width - x - root.mix(8, 12)) / scale

        Text {
            width: parent.width
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.source.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.barText
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }

        Text {
            width: parent.width
            height: root.mix(10, 13)
            verticalAlignment: Text.AlignVCenter
            text: root.source.artist
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.barMuted
            font.pixelSize: 9
        }
    }

    // ---- time: only on the card, it fades in on the way down ----
    Rectangle {
        id: line
        opacity: Math.max(0, (root.stretch - 0.25) / 0.75)
        visible: root.source.timed && opacity > 0
        x: root.lineX
        y: root.lineY
        width: root.lineWidth
        height: 4
        radius: height / 2
        color: root.edge(0.18)

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.source.position / Math.max(1, root.source.length)))
            height: parent.height
            radius: parent.radius
            color: Theme.barAccent
        }
    }

    Text {
        x: root.lineX
        y: root.lineY + 8
        opacity: Math.max(0, (root.stretch - 0.5) * 2)
        visible: opacity > 0
        text: root.source.timed ? root.clock(root.source.position) : "Live"
        color: Theme.barMuted
        font.pixelSize: 10
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: root.lineX
        y: root.lineY + 8
        opacity: Math.max(0, (root.stretch - 0.5) * 2)
        visible: opacity > 0 && root.source.timed
        text: root.clock(root.source.length)
        color: Theme.barMuted
        font.pixelSize: 10
    }
}
