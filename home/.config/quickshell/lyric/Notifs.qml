pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification daemon. Every notification stays tracked (history for a later
// panel); `popups` is only the ones currently showing as cards.
Singleton {
    id: notifs

    property bool dnd: false
    property list<QtObject> popups: []
    readonly property int count: server.trackedNotifications.values.length
    readonly property var history: server.trackedNotifications

    function dismissPopup(n) { popups = popups.filter(p => p !== n) }
    function clearAll() {
        popups = [];
        for (const n of server.trackedNotifications.values.slice()) n.dismiss();
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            // Critical ones still show in Do Not Disturb.
            if (!notifs.dnd || n.urgency === NotificationUrgency.Critical)
                notifs.popups = [n, ...notifs.popups];
            n.closed.connect(() => notifs.dismissPopup(n));
        }
    }

    IpcHandler {
        target: "notifications"
        function clear(): void { notifs.clearAll() }
        function toggleDnd(): void { notifs.dnd = !notifs.dnd }
        function dndStatus(): string { return notifs.dnd ? "on" : "off" }
    }
}
