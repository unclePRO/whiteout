// The power menu: the whole screen turns to frosted glass with a row of large tiles on it.
// Super+Escape opens it (config/hypr/modules/binds.lua), and so does "Power" in the logo menu. Both run whiteout-power:
//   quickshell -c whiteout ipc call power toggle
//
// Keys: arrows or Tab and Enter, or the letter on a tile. Esc or a click beside the tiles closes it.
// Whatever would close your programs asks for a second press, so one wrong key never costs you unsaved work.
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    // Off because on some laptops wifi and Bluetooth do not come back after sleep. Set to true to get the Sleep tile.
    readonly property bool sleepTile: false

    readonly property var tiles: [
        { label: "Lock", key: "L", icon: "lock", command: "loginctl lock-session" },
        { label: "Sleep", key: "S", icon: "moon", command: "systemctl suspend", hidden: !sleepTile },
        { label: "Log out", key: "O", icon: "logout", confirm: true,
          command: "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'" },
        { label: "Restart", key: "R", icon: "restart", confirm: true, command: "systemctl reboot" },
        { label: "Shut down", key: "P", icon: "power", confirm: true, command: "systemctl poweroff" }
    ].filter(t => !t.hidden)

    property bool shown: false
    property int selected: 0
    property int armed: -1          // the tile that waits for its second press
    property string uptime: ""

    // The screen you are working on gets the tiles; other screens only turn to glass.
    property string screenName: ""

    function open() {
        const here = Hyprland.focusedMonitor;
        const names = Quickshell.screens.map(s => s.name);
        root.screenName = here && names.includes(here.name) ? here.name : (names[0] ?? "");
        root.selected = 0;
        root.armed = -1;
        uptimeFile.reload();
        root.shown = true;
        idle.restart();
    }

    function close() {
        root.shown = false;
        root.armed = -1;
        idle.stop();
    }

    function select(i) {
        const n = root.tiles.length;
        root.selected = (i + n) % n;
        if (root.armed !== root.selected)
            root.armed = -1;
    }

    function press(i) {
        const tile = root.tiles[i];
        root.select(i);
        if (tile.confirm && root.armed !== i) {
            root.armed = i;
            disarm.restart();
            return;
        }
        root.close();
        Quickshell.execDetached(["sh", "-c", tile.command]);
    }

    function key(event) {
        event.accepted = true;
        idle.restart();
        if (event.key === Qt.Key_Escape) {
            root.close();
        } else if (event.isAutoRepeat && event.key !== Qt.Key_Left && event.key !== Qt.Key_Right) {
            return;                 // a key that is held down is not a second press
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
            root.select(root.selected - 1);
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
            root.select(root.selected + 1);
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.press(root.selected);
        } else if (!(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            const i = root.tiles.findIndex(t => t.key === event.text.toUpperCase());
            if (i >= 0)
                root.press(i);
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            if (root.shown)
                root.close();
            else
                root.open();
        }

        function hide(): void {
            root.close();
        }
    }

    // The second press has to come within this time.
    Timer {
        id: disarm
        interval: 4000
        onTriggered: root.armed = -1
    }

    // Nobody there: give the desktop back.
    Timer {
        id: idle
        interval: 60000
        onTriggered: root.close()
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const s = parseFloat(text());
            if (isNaN(s))
                return;
            const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
            root.uptime = "Up " + (d > 0 ? d + " d " : "") + (d > 0 || h > 0 ? h + " h " : "") + m + " min";
        }
    }

    readonly property var bat: UPower.displayDevice
    readonly property string batteryText: bat !== null && bat.isPresent && bat.type === UPowerDeviceType.Battery ? "Battery " + Math.round(bat.percentage * 100) + "%" : ""

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData
            readonly property bool here: modelData.name === root.screenName
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            visible: root.shown
            exclusionMode: ExclusionMode.Ignore

            // Hyprland matches this name in config/hypr/modules/rules.lua and blurs the desktop behind it.
            WlrLayershell.namespace: "whiteout-power"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: win.here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // The pane: deep ice in white mode, night in black mode, darker towards the edges.
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(Theme.barBottom.r, Theme.barBottom.g, Theme.barBottom.b, 0.80) }
                    GradientStop { position: 0.5; color: Qt.rgba(Theme.barTop.r, Theme.barTop.g, Theme.barTop.b, 0.62) }
                    GradientStop { position: 1.0; color: Qt.rgba(Theme.barBottom.r, Theme.barBottom.g, Theme.barBottom.b, 0.84) }
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onClicked: root.close()
            }

            Item {
                id: stage
                anchors.fill: parent
                visible: win.here
                focus: true
                Keys.onPressed: event => root.key(event)

                // 1 on a laptop; tiles shrink a little on a narrow screen
                readonly property real unit: Math.min(1, width / (root.tiles.length * 200 + 60))

                Row {
                    id: row
                    anchors.centerIn: parent
                    spacing: 22 * stage.unit

                    Repeater {
                        model: root.tiles

                        delegate: Item {
                            id: tile

                            required property var modelData
                            required property int index
                            readonly property bool current: root.selected === index
                            readonly property bool armed: root.armed === index
                            readonly property color tint: armed ? Theme.barDanger : Theme.barAccent

                            width: 168 * stage.unit
                            height: 188 * stage.unit
                            scale: current ? 1.04 : 1
                            opacity: 0

                            Behavior on scale {
                                NumberAnimation { duration: 170; easing.type: Easing.OutCubic }
                            }

                            // the tiles come up one after the other
                            SequentialAnimation {
                                id: rise
                                PropertyAction { target: tile; property: "opacity"; value: 0 }
                                PauseAnimation { duration: tile.index * 35 }
                                ParallelAnimation {
                                    NumberAnimation { target: tile; property: "opacity"; to: 1; duration: 170 }
                                    NumberAnimation { target: lift; property: "y"; from: 18; to: 0; duration: 240; easing.type: Easing.OutCubic }
                                }
                            }
                            Connections {
                                target: root
                                function onShownChanged() {
                                    if (root.shown)
                                        rise.restart();
                                }
                            }

                            Item {
                                id: lift
                                width: parent.width
                                height: parent.height

                                // light around the selected tile
                                Rectangle {
                                    anchors.fill: card
                                    anchors.margins: -5
                                    radius: card.radius + 5
                                    color: "transparent"
                                    border.width: 5
                                    border.color: tile.tint
                                    opacity: tile.current ? 0.16 : 0

                                    Behavior on opacity {
                                        NumberAnimation { duration: 150 }
                                    }
                                }

                                // keeps windows behind the tile from showing through its words
                                Rectangle {
                                    anchors.fill: card
                                    radius: card.radius
                                    color: Theme.barBottom
                                    opacity: 0.45
                                }

                                Rectangle {
                                    id: card
                                    anchors.fill: parent
                                    radius: 20 * stage.unit
                                    // thicker glass than the pane behind it, lit from above
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, tile.current ? 0.20 : 0.12) }
                                        GradientStop { position: 0.45; color: Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, tile.current ? 0.09 : 0.045) }
                                        GradientStop { position: 1.0; color: Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, tile.current ? 0.13 : 0.07) }
                                    }
                                    border.width: tile.current ? 1.5 : 1
                                    border.color: tile.current ? tile.tint : Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, 0.26)

                                    Behavior on border.color {
                                        ColorAnimation { duration: 150 }
                                    }

                                    Icon {
                                        anchors {
                                            horizontalCenter: parent.horizontalCenter
                                            verticalCenter: parent.verticalCenter
                                            verticalCenterOffset: -18 * stage.unit
                                        }
                                        name: tile.modelData.icon
                                        size: (tile.modelData.icon === "lock" ? 62 : 52) * stage.unit    // (the lock is drawn smaller on its grid)
                                        strokeWidth: 1.3
                                        color: tile.current ? tile.tint : Theme.barText
                                    }

                                    Text {
                                        anchors {
                                            horizontalCenter: parent.horizontalCenter
                                            bottom: parent.bottom
                                            bottomMargin: 34 * stage.unit
                                        }
                                        text: tile.armed ? "Press again" : tile.modelData.label
                                        color: tile.armed ? Theme.barDanger : Theme.barText
                                        font.pixelSize: 17 * stage.unit
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        anchors {
                                            right: parent.right
                                            top: parent.top
                                            rightMargin: 14 * stage.unit
                                            topMargin: 11 * stage.unit
                                        }
                                        text: tile.modelData.key
                                        color: Theme.barMuted
                                        font.pixelSize: 13 * stage.unit
                                    }

                                    // the time left for the second press
                                    Rectangle {
                                        id: fuse
                                        visible: tile.armed
                                        anchors {
                                            horizontalCenter: parent.horizontalCenter
                                            bottom: parent.bottom
                                            bottomMargin: 18 * stage.unit
                                        }
                                        height: 3
                                        radius: 1.5
                                        color: Theme.barDanger

                                        NumberAnimation on width {
                                            running: tile.armed
                                            from: 84 * stage.unit
                                            to: 0
                                            duration: disarm.interval
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    // only a real move selects: the menu may open right under the pointer
                                    onPositionChanged: {
                                        idle.restart();
                                        if (root.selected !== tile.index)
                                            root.select(tile.index);
                                    }
                                    onClicked: root.press(tile.index)
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        top: row.bottom
                        topMargin: 40
                    }
                    text: [root.uptime, root.batteryText].filter(t => t !== "").join("   ·   ")
                    color: Theme.barText
                    opacity: 0.8
                    font.pixelSize: 13
                }
            }
        }
    }
}
