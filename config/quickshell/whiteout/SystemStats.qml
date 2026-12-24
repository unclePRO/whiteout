// CPU load, memory use and CPU temperature, refreshed every 4 seconds, and every 1.5 while you look at the numbers.
// Everything is read straight from /proc and /sys, so no extra program is needed.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property real cpu: 0          // 0..1
    property real ramUsedGiB: 0
    property real ramTotalGiB: 0
    property real ram: 0          // 0..1
    property real temp: -1        // degrees C, -1 = unknown
    property string tempPath: ""
    property bool watched: false  // set by the CPU icon while its dropdown is open

    property var _last: null

    function parseStat(text) {
        const m = text.match(/^cpu\s+(.*)$/m);
        if (!m)
            return;
        const v = m[1].trim().split(/\s+/).map(Number);
        const idle = (v[3] || 0) + (v[4] || 0);
        let total = 0;
        for (let i = 0; i < Math.min(v.length, 8); i++)
            total += v[i] || 0;
        if (root._last) {
            const dt = total - root._last.total;
            const di = idle - root._last.idle;
            if (dt > 0)
                root.cpu = Math.max(0, Math.min(1, 1 - di / dt));
        }
        root._last = { total: total, idle: idle };
    }

    function parseMem(text) {
        const t = text.match(/^MemTotal:\s+(\d+)/m);
        const a = text.match(/^MemAvailable:\s+(\d+)/m);
        if (!t || !a)
            return;
        const total = Number(t[1]) / 1048576;
        const used = total - Number(a[1]) / 1048576;
        root.ramTotalGiB = total;
        root.ramUsedGiB = used;
        root.ram = total > 0 ? used / total : 0;
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: root.parseStat(text())
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: root.parseMem(text())
    }

    // Finds the CPU temperature sensor once (whiteout-cpu-temp knows the names Intel and AMD use).
    Process {
        id: findTemp
        running: true
        command: [Quickshell.env("HOME") + "/.local/bin/whiteout-cpu-temp"]
        stdout: StdioCollector {
            onStreamFinished: root.tempPath = text.trim()
        }
    }

    FileView {
        id: tempFile
        path: root.tempPath
        printErrors: false
        onLoaded: {
            const v = parseInt(text());
            if (!isNaN(v))
                root.temp = v / 1000;
        }
    }

    Timer {
        interval: root.watched ? 1500 : 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            memFile.reload();
            if (root.tempPath !== "")
                tempFile.reload();
        }
    }
}
