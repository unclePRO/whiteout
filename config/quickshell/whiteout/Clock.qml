// Two-line clock: 24-hour time on top, short date under it.
import Quickshell
import QtQuick

Column {
    spacing: -1

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.text
        font.pixelSize: 13
        font.bold: true
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "ddd d MMM")
        color: Theme.textMuted
        font.pixelSize: 9
    }
}
