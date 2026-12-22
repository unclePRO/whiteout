// The top bar: a thin full-width strip with a crisp 1 px bottom edge and a soft shadow under it.
//   left: Fedora logo menu, workspaces     middle: clock     right: tray, CPU, network, bluetooth, sound, battery, theme toggle, bell
// White mode is translucent so Hyprland can blur what is behind it (frosted glass);
// black mode is solid (Theme.barOpacity).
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
        color: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, Theme.barOpacity)

        // Crisp 1 px edge along the bottom: it is what separates the bar from the wallpaper.
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 1
            color: Qt.rgba(Theme.edgeColor.r, Theme.edgeColor.g, Theme.edgeColor.b, Theme.edgeOpacity)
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
        anchors {
            left: body.left
            leftMargin: 6
            verticalCenter: body.verticalCenter
        }
        spacing: 8

        LogoButton {}

        Workspaces {}
    }

    // ---- middle
    Clock {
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
