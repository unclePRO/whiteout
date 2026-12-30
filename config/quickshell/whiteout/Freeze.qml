// Holds the screen still while you pick a region for a screenshot (see bin/whiteout-screenshot).
// whiteout-screenshot takes the picture first, then asks this file to show it over everything:
//   quickshell -c whiteout ipc call freeze hold /path/to/shot.png 1.0      (file, pixels per screen pixel)
//   quickshell -c whiteout ipc call freeze hide
// The picture is the whole desktop as grim captured it, so with several screens every screen shows its own part.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    property string source: ""
    property real pixelScale: 1
    property bool shown: false

    // The rectangle all screens together cover (in screen coordinates).
    readonly property var box: {
        let x0 = 1e9, y0 = 1e9;
        for (let i = 0; i < Quickshell.screens.length; i++) {
            x0 = Math.min(x0, Quickshell.screens[i].x);
            y0 = Math.min(y0, Quickshell.screens[i].y);
        }
        return { x: x0, y: y0 };
    }

    IpcHandler {
        target: "freeze"

        // must not be called "show": some Quickshell versions read that word as their own command
        function hold(path: string, scale: real): void {
            root.source = "file://" + path;
            root.pixelScale = scale > 0 ? scale : 1;
            root.shown = true;
            safety.restart();
        }

        function hide(): void {
            root.shown = false;
            safety.stop();
        }
    }

    // If the screenshot command dies before it hides the picture, the screen must not stay frozen.
    Timer {
        id: safety
        interval: 120000
        onTriggered: root.shown = false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "black"
            visible: root.shown
            exclusionMode: ExclusionMode.Ignore

            // Clicks go through to the selection tool that is drawn on top.
            mask: Region {}

            // Hyprland matches this name in config/hypr/modules/rules.lua so the picture appears without a fade.
            WlrLayershell.namespace: "whiteout-freeze"
            WlrLayershell.layer: WlrLayer.Overlay

            Image {
                anchors.fill: parent
                source: root.shown ? root.source : ""
                cache: false
                asynchronous: false
                fillMode: Image.Stretch
                smooth: true
                sourceClipRect: Qt.rect((win.modelData.x - root.box.x) * root.pixelScale,
                                        (win.modelData.y - root.box.y) * root.pixelScale,
                                        win.modelData.width * root.pixelScale,
                                        win.modelData.height * root.pixelScale)
            }
        }
    }
}
