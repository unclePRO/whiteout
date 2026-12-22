// The inside of the calendar dropdown: a month grid, the events of the picked day, and a row to add one.
// It reads and changes events through "store" (the Clock), which has eventsOn(), addEvent(), removeEvent().
import QtQuick

Column {
    id: root

    property var store: null
    property date today: new Date()

    // the month on show and the day picked
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property string selected: todayKey

    // 1 = the week starts on Monday, 0 = on Sunday
    readonly property int weekStart: 1
    readonly property var weekdays: weekStart === 1 ? ["M", "T", "W", "T", "F", "S", "S"] : ["S", "M", "T", "W", "T", "F", "S"]
    readonly property int firstOffset: (new Date(year, month, 1).getDay() - weekStart + 7) % 7
    readonly property string todayKey: Qt.formatDate(today, "yyyy-MM-dd")

    spacing: 8

    function goToday() {
        year = today.getFullYear();
        month = today.getMonth();
        selected = todayKey;
        titleInput.text = "";
        timeInput.text = "";
    }

    function shift(delta) {
        const d = new Date(year, month + delta, 1);
        year = d.getFullYear();
        month = d.getMonth();
    }

    // "7:30" -> "07:30"; "" -> ""; anything else -> null (not a time)
    function parseTime(s) {
        const t = s.trim();
        if (t === "")
            return "";
        const m = /^(\d{1,2}):(\d{2})$/.exec(t);
        if (!m || Number(m[1]) > 23 || Number(m[2]) > 59)
            return null;
        return (m[1].length === 1 ? "0" : "") + m[1] + ":" + m[2];
    }

    function submit() {
        const title = titleInput.text.trim();
        const time = parseTime(timeInput.text);
        if (title === "" || time === null || selected === "")
            return;
        store.addEvent(selected, time, title);
        titleInput.text = "";
        timeInput.text = "";
    }

    // ---- month and arrows ----
    Item {
        width: parent.width
        height: 28

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.locale().monthName(root.month, Locale.LongFormat) + " " + root.year
            color: Theme.text
            font.pixelSize: 14
            font.bold: true
        }

        Row {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            spacing: 2

            BarButton {
                width: 50
                height: 24
                cornerRadius: 6
                onClicked: root.goToday()

                Text {
                    anchors.centerIn: parent
                    text: "Today"
                    color: Theme.accent
                    font.pixelSize: 12
                }
            }

            BarButton {
                width: 26
                height: 24
                cornerRadius: 6
                onClicked: root.shift(-1)

                Icon {
                    anchors.centerIn: parent
                    size: 14
                    name: "chevronLeft"
                    color: Theme.text
                }
            }

            BarButton {
                width: 26
                height: 24
                cornerRadius: 6
                onClicked: root.shift(1)

                Icon {
                    anchors.centerIn: parent
                    size: 14
                    name: "chevronRight"
                    color: Theme.text
                }
            }
        }
    }

    // ---- weekday letters ----
    Row {
        width: parent.width

        Repeater {
            model: root.weekdays

            delegate: Text {
                required property string modelData
                width: root.width / 7
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.textMuted
                font.pixelSize: 11
            }
        }
    }

    // ---- the days (6 weeks, so the panel never changes height) ----
    Grid {
        id: grid
        columns: 7
        width: parent.width

        Repeater {
            model: 42

            delegate: Item {
                id: cell
                required property int index
                readonly property date day: new Date(root.year, root.month, index - root.firstOffset + 1)
                readonly property string key: Qt.formatDate(day, "yyyy-MM-dd")
                readonly property bool inMonth: day.getMonth() === root.month
                readonly property bool isToday: key === root.todayKey
                readonly property bool isSelected: key === root.selected
                readonly property int count: root.store ? root.store.eventsOn(key).length : 0

                width: grid.width / 7
                height: 36

                BarButton {
                    anchors.centerIn: parent
                    width: parent.width - 4
                    height: parent.height - 2
                    cornerRadius: 8
                    onClicked: {
                        root.selected = cell.key;
                        if (!cell.inMonth) {
                            root.year = cell.day.getFullYear();
                            root.month = cell.day.getMonth();
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: cell.isSelected ? Theme.accent : "transparent"
                        border.width: cell.isToday && !cell.isSelected ? 1 : 0
                        border.color: Theme.accent
                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }
                    }

                    Text {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            verticalCenter: parent.verticalCenter
                            verticalCenterOffset: -2
                        }
                        text: cell.day.getDate()
                        font.pixelSize: 13
                        font.bold: cell.isToday
                        color: cell.isSelected ? Theme.accentContrast : (cell.isToday ? Theme.accent : Theme.text)
                        opacity: cell.inMonth ? 1 : 0.4
                    }

                    // a dot under days that have events
                    Rectangle {
                        visible: cell.count > 0
                        width: 4
                        height: 4
                        radius: 2
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 3
                        }
                        color: cell.isSelected ? Theme.accentContrast : Theme.accent
                    }
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.border
    }

    // ---- the picked day ----
    Text {
        text: root.selected === "" ? "" : Qt.formatDate(new Date(root.selected + "T12:00:00"), "dddd, d MMMM")
        color: Theme.text
        font.pixelSize: 13
        font.bold: true
    }

    Text {
        visible: root.store && root.store.eventsOn(root.selected).length === 0
        text: "No events"
        color: Theme.textMuted
        font.pixelSize: 12
    }

    Flickable {
        id: flick
        width: parent.width
        height: Math.min(contentHeight, 132)
        contentWidth: width
        contentHeight: list.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        visible: height > 0

        Column {
            id: list
            width: flick.width
            spacing: 2

            Repeater {
                model: root.store ? root.store.eventsOn(root.selected) : []

                delegate: BarButton {
                    id: item
                    required property var modelData

                    width: list.width
                    height: 32
                    cornerRadius: 8

                    Rectangle {
                        id: bar
                        width: 3
                        height: 16
                        radius: 1.5
                        color: item.modelData.done ? Theme.textMuted : Theme.accent
                        anchors {
                            left: parent.left
                            leftMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                    }

                    Text {
                        id: when
                        width: 44
                        anchors {
                            left: bar.right
                            leftMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        text: item.modelData.time !== "" ? item.modelData.time : "All day"
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }

                    Text {
                        anchors {
                            left: when.right
                            leftMargin: 6
                            right: remove.left
                            rightMargin: 6
                            verticalCenter: parent.verticalCenter
                        }
                        elide: Text.ElideRight
                        text: item.modelData.title
                        color: item.modelData.done ? Theme.textMuted : Theme.text
                        font.pixelSize: 13
                        font.strikeout: item.modelData.done
                    }

                    BarButton {
                        id: remove
                        width: 24
                        height: 24
                        cornerRadius: 6
                        visible: item.hovered || removeHover.containsMouse
                        anchors {
                            right: parent.right
                            rightMargin: 4
                            verticalCenter: parent.verticalCenter
                        }
                        onClicked: root.store.removeEvent(item.modelData.id)

                        Icon {
                            anchors.centerIn: parent
                            size: 14
                            name: "trash"
                            color: Theme.danger
                        }

                        MouseArea {
                            id: removeHover
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.NoButton
                        }
                    }
                }
            }
        }
    }

    // ---- add an event ----
    Row {
        width: parent.width
        spacing: 6

        Rectangle {
            width: parent.width - timeBox.width - addButton.width - 12
            height: 32
            radius: 8
            color: Theme.surfaceAlt
            border.width: 1
            border.color: titleInput.activeFocus ? Theme.accent : Theme.border

            TextInput {
                id: titleInput
                anchors {
                    left: parent.left
                    leftMargin: 10
                    right: parent.right
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                color: Theme.text
                font.pixelSize: 13
                clip: true
                onAccepted: root.submit()

                Text {
                    visible: titleInput.text === ""
                    text: "Add an event…"
                    color: Theme.textMuted
                    font.pixelSize: 13
                }
            }
        }

        Rectangle {
            id: timeBox
            width: 64
            height: 32
            radius: 8
            color: Theme.surfaceAlt
            border.width: 1
            border.color: root.parseTime(timeInput.text) === null ? Theme.danger : (timeInput.activeFocus ? Theme.accent : Theme.border)

            TextInput {
                id: timeInput
                anchors {
                    left: parent.left
                    leftMargin: 8
                    right: parent.right
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                color: Theme.text
                font.pixelSize: 13
                horizontalAlignment: TextInput.AlignHCenter
                maximumLength: 5
                inputMethodHints: Qt.ImhPreferNumbers
                clip: true
                onAccepted: root.submit()

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: timeInput.text === ""
                    text: "HH:mm"
                    color: Theme.textMuted
                    font.pixelSize: 13
                }
            }
        }

        BarButton {
            id: addButton
            width: 32
            height: 32
            cornerRadius: 8
            onClicked: root.submit()

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Theme.accent
            }

            Icon {
                anchors.centerIn: parent
                size: 15
                name: "plus"
                color: Theme.accentContrast
            }
        }
    }

    Text {
        text: "Leave the time empty for an all-day event. Timed events send a reminder."
        width: parent.width
        wrapMode: Text.WordWrap
        color: Theme.textMuted
        font.pixelSize: 10
    }
}
