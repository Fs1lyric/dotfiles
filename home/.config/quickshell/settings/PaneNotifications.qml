import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.notifications || null : null
    spacing: 18

    Hero {
        icon: T.icon("preferences-system-notifications"); tint: "#ff3b30"; title: "Notifications"
        text: "Choose whether notifications appear on screen. Silenced ones still collect in Notification Center."
    }
    Card {
        SRow {
            title: "Do Not Disturb"
            subtitle: "Silence notification banners and sounds."
            icon: T.icon("notifications-disabled"); iconColor: "#5e5ce6"
            Toggle { checked: !!(pane.d && pane.d.dnd); accent: view ? view.accent : "#0a84ff"
                     onToggled: on => view.act(["notifications", "dnd", on ? "on" : "off"]) }
        }
    }
}
