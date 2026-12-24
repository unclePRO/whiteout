// Colors, fonts and sizes shared by everything in the shell.
// Colors come from ~/.local/state/whiteout/quickshell-colors.json, which whiteout-theme writes whenever you
// switch mode. This file is watched, so the bar recolors itself without a restart.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // ---- sizes
    readonly property int barHeight: 30
    readonly property int shadowSize: 12
    readonly property int radius: 6

    // ---- fonts (the number font is installed by the installer, see assets/fonts)
    readonly property string fontDisplay: "Rubik Wet Paint"

    // ---- colors: black mode until the file has been read
    property string mode: "black"
    property real barOpacity: 1.0
    // the soft shadow under the bar: dark on white mode, a light gray-green on black mode so the bar
    // stays visibly separate from a dark wallpaper
    property color shadowColor: "#9AAFA0"
    property real shadowOpacity: 0.28
    // a 1 px line along the bottom edge of the bar (the crisp edge that makes glass look like glass)
    property color edgeColor: "#FFFFFF"
    property real edgeOpacity: 0.14
    property color bg: "#050806"
    property color surface: "#0B120D"
    property color surfaceAlt: "#121C15"
    property color border: "#1E2D22"
    property color text: "#E6F2E8"
    property color textMuted: "#7F9585"
    property color accent: "#39FF14"
    property color accentContrast: "#04110A"
    property color success: "#39FF14"
    property color warning: "#FFB020"
    property color danger: "#FF5252"

    // ---- the bar has its own colors: in white mode it is deep glacier blue with pale ice on it, so it stands out from
    // the pale terminals and wallpaper. Menus and popups use the colors above.
    property color barTop: "#0C1510"
    property color barBottom: "#040705"
    property color barText: "#E6F2E8"
    property color barMuted: "#7F9585"
    property color barAccent: "#39FF14"
    property color barAccentContrast: "#04110A"
    property color barSuccess: "#39FF14"
    property color barWarning: "#FFB020"
    property color barDanger: "#FF5252"

    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")

    property string _raw: ""

    function apply(raw) {
        if (raw === root._raw)
            return;     // read again below every couple of seconds, nearly always unchanged
        root._raw = raw;
        try {
            const d = JSON.parse(raw);
            const c = d.colors;
            root.mode = d.mode;
            root.barOpacity = d.barOpacity;
            root.shadowColor = d.shadowColor;
            root.shadowOpacity = d.shadowOpacity;
            root.edgeColor = d.edgeColor;
            root.edgeOpacity = d.edgeOpacity;
            root.bg = c.bg;
            root.surface = c.surface;
            root.surfaceAlt = c.surfaceAlt;
            root.border = c.border;
            root.text = c.text;
            root.textMuted = c.textMuted;
            root.accent = c.accent;
            root.accentContrast = c.onAccent;
            root.success = c.success;
            root.warning = c.warning;
            root.danger = c.danger;
            const b = d.bar || {};     // (missing only until whiteout-theme has written the file once after an update)
            root.barTop = b.top || c.bg;
            root.barBottom = b.bottom || c.bg;
            root.barText = b.text || c.text;
            root.barMuted = b.textMuted || c.textMuted;
            root.barAccent = b.accent || c.accent;
            root.barAccentContrast = b.onAccent || c.onAccent;
            root.barSuccess = b.success || c.success;
            root.barWarning = b.warning || c.warning;
            root.barDanger = b.danger || c.danger;
        } catch (e) {
            console.warn("whiteout: could not read the theme colors: " + e);
        }
    }

    FileView {
        id: file
        path: root.stateHome + "/whiteout/quickshell-colors.json"
        watchChanges: true
        onFileChanged: this.reload()
        onLoaded: root.apply(this.text())
    }

    // whiteout-theme replaces the file instead of editing it, which a file watcher can miss,
    // so also look again every couple of seconds (the file is tiny).
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: file.reload()
    }
}
