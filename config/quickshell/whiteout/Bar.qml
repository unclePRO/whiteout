// The top bar: a thin full-width strip of dark glass with a line of light along the bottom and a soft shadow under it.
// White mode: deep glacier water under a rim of ice. Black mode: the same strip, nearly black, with a dim teal rim.
//   left: logo menu, workspaces, the song that is playing     middle: clock     right: tray, CPU, network, bluetooth, sound, battery, theme toggle, bell
// It is slightly see-through (Theme.barOpacity), so Hyprland's glass behind it shows a little.
import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    // The window is a little taller than the bar to hold the shadow, but only the bar reserves space.
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight + Theme.shadowSize
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.barHeight
    color: "transparent"

    // the color of light on the bar's edge, at a share (0..1) of its full strength
    function rim(share) {
        return Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, Theme.edgeOpacity * share);
    }

    // Clicks on the shadow strip go through to the window below.
    mask: Region {
        item: body
    }

    // Hyprland matches this name in config/hypr/modules/rules.lua to blur the bar.
    WlrLayershell.namespace: "whiteout-bar"

    Rectangle {
        id: body
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: Theme.barHeight
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(Theme.barTop.r, Theme.barTop.g, Theme.barTop.b, Theme.barOpacity) }
            GradientStop { position: 1.0; color: Qt.rgba(Theme.barBottom.r, Theme.barBottom.g, Theme.barBottom.b, Theme.barOpacity) }
        }

        // Light sinking into the ice: a few wide, uneven patches, so the strip is not one flat color.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: bar.rim(0.05) }
                GradientStop { position: 0.13; color: bar.rim(0.015) }
                GradientStop { position: 0.31; color: bar.rim(0.07) }
                GradientStop { position: 0.44; color: bar.rim(0.02) }
                GradientStop { position: 0.68; color: bar.rim(0.055) }
                GradientStop { position: 0.83; color: bar.rim(0.0) }
                GradientStop { position: 1.00; color: bar.rim(0.04) }
            }
        }

        // The rim glows a little into the glass above it.
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 7
            gradient: Gradient {
                GradientStop { position: 0.0; color: bar.rim(0.0) }
                GradientStop { position: 1.0; color: bar.rim(0.13) }
            }
        }

        // The rim: a 1 px line of ice along the bottom, brighter on some stretches than on others.
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: bar.rim(0.45) }
                GradientStop { position: 0.09; color: bar.rim(0.95) }
                GradientStop { position: 0.27; color: bar.rim(0.40) }
                GradientStop { position: 0.41; color: bar.rim(0.70) }
                GradientStop { position: 0.55; color: bar.rim(0.35) }
                GradientStop { position: 0.74; color: bar.rim(1.00) }
                GradientStop { position: 0.88; color: bar.rim(0.50) }
                GradientStop { position: 1.00; color: bar.rim(0.75) }
            }
        }
    }

    Rectangle {
        anchors {
            top: body.bottom
            left: parent.left
            right: parent.right
        }
        height: Theme.shadowSize
        // An eased fade (not a straight line), so the shadow looks soft instead of like a stripe.
        gradient: Gradient {
            GradientStop { position: 0.00; color: Qt.rgba(Theme.shadowColor.r, Theme.shadowColor.g, Theme.shadowColor.b, Theme.shadowOpacity) }
            GradientStop { position: 0.20; color: Qt.rgba(Theme.shadowColor.r, Theme.shadowColor.g, Theme.shadowColor.b, Theme.shadowOpacity * 0.55) }
            GradientStop { position: 0.50; color: Qt.rgba(Theme.shadowColor.r, Theme.shadowColor.g, Theme.shadowColor.b, Theme.shadowOpacity * 0.18) }
            GradientStop { position: 0.80; color: Qt.rgba(Theme.shadowColor.r, Theme.shadowColor.g, Theme.shadowColor.b, Theme.shadowOpacity * 0.04) }
            GradientStop { position: 1.00; color: Qt.rgba(Theme.shadowColor.r, Theme.shadowColor.g, Theme.shadowColor.b, 0.0) }
        }
    }

    // ---- left
    Row {
        id: left
        anchors {
            left: body.left
            leftMargin: 6
            verticalCenter: body.verticalCenter
        }
        spacing: 16

        LogoButton {}

        Workspaces {}
    }

    NowPlaying {
        anchors {
            left: left.right
            leftMargin: 22 - hoverPad       // 22 px of clear space between the numbers and the cover
            top: body.top
        }
        height: Theme.barHeight
        barWindow: bar
        maxWidth: clock.x - left.x - left.width - 22 - 16     // never into the clock
    }

    // ---- middle
    Clock {
        id: clock
        anchors.centerIn: body
    }

    // ---- right
    Row {
        anchors {
            right: body.right
            rightMargin: 6
            verticalCenter: body.verticalCenter
        }
        spacing: 4

        TrayButton {}

        CpuButton {}

        NetworkButton {}

        BluetoothButton {}

        VolumeButton {}

        BatteryButton {}

        ThemeToggle {}

        BellButton {}
    }
}
