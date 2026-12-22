// The clock: 24-hour time on top, the date under it. Click it for a calendar and an event planner:
// pick a day, add events (with an optional time), delete them. Events are kept in
// ~/.local/state/whiteout/events.json, and an event with a time sends a notification when it is due.
import Quickshell
import Quickshell.Io
import QtQuick

BarButton {
    id: root
    onBar: true

    width: face.width + 22
    height: 26
    active: panel.open

    // ---- the events ----
    // each one: { id, date: "2026-12-22", time: "18:30" or "", title, done }
    property var events: []
    property int serial: 0

    function dateKey(d) {
        return Qt.formatDate(d, "yyyy-MM-dd");
    }

    // the events of one day, timed ones first in time order
    function eventsOn(key) {
        return events
            .filter(e => e.date === key)
            .sort((a, b) => (a.time || "99:99").localeCompare(b.time || "99:99"));
    }

    function addEvent(key, time, title) {
        serial += 1;
        const ev = { id: Date.now() * 1000 + (serial % 1000), date: key, time: time, title: title, done: false };
        events = events.concat([ev]);
        save();
    }

    function removeEvent(id) {
        events = events.filter(e => e.id !== id);
        save();
    }

    function load(raw) {
        try {
            const v = JSON.parse(raw);
            events = Array.isArray(v) ? v : [];
        } catch (e) {
            events = [];
        }
    }

    function save() {
        file.setText(JSON.stringify(events, null, 1));
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/whiteout/events.json"
        watchChanges: true
        onFileChanged: this.reload()
        onLoaded: root.load(this.text())
        onLoadFailed: root.events = []
    }

    // notify when a timed event of today is due (checked twice a minute)
    function checkReminders() {
        const now = new Date();
        const today = dateKey(now);
        const hm = Qt.formatTime(now, "HH:mm");
        let changed = false;
        const next = events.map(e => {
            if (!e.done && e.time && e.date === today && e.time <= hm) {
                Quickshell.execDetached(["notify-send", "-a", "Calendar", e.title, e.time]);
                changed = true;
                return Object.assign({}, e, { done: true });
            }
            return e;
        });
        if (changed) {
            events = next;
            save();
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.checkReminders()
    }

    // ---- the face ----
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        id: face
        anchors.centerIn: parent
        spacing: -1

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.barText
            font.pixelSize: 13
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            color: Theme.barMuted
            font.pixelSize: 9
        }
    }

    onClicked: panel.open = !panel.open

    DropPanel {
        id: panel
        anchor.item: root
        anchor.edges: Edges.Bottom      // centered under the clock
        anchor.gravity: Edges.Bottom
        panelWidth: 336

        onOpenChanged: {
            if (open)
                view.goToday();
        }

        CalendarView {
            id: view
            width: parent.width
            store: root
            today: clock.date
        }
    }
}
