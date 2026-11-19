import QtQuick
import Quickshell
import Quickshell.Wayland

// Notification cards, stacked under the bar on the right. Hidden while the
// control center is open, since its history shows the same notifications.
PanelWindow {
    id: popups

    anchors { top: true; right: true }
    margins { top: 10; right: 12 }
    implicitWidth: 380
    implicitHeight: Math.max(1, column.implicitHeight)
    visible: Notifs.popups.length > 0 && Panels.open !== "control"
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "qs-lyric-notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region { item: column }

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            model: Notifs.popups
            delegate: NotificationCard {
                required property var modelData
                notification: modelData
                width: column.width
            }
        }
    }
}
