// Whiteout's notification server: apps send notifications here (instead of to mako or another daemon).
// It only keeps the data. The popups are drawn by NotificationPopups.qml and the history by BellButton.qml.
//   Notifs.model   every notification that has not been dismissed (oldest first, a live list)
//   Notifs.list    the same as a plain array, newest first
//   Notifs.dnd     do not disturb: popups stay hidden, notifications still land in the history
pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false

    readonly property var model: server.trackedNotifications
    readonly property var list: server.trackedNotifications ? Array.from(server.trackedNotifications.values).reverse() : []

    NotificationServer {
        id: server

        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        // Keep every notification until the user dismisses it (that is what makes the history).
        onNotification: n => {
            n.tracked = true;
        }
    }
}
