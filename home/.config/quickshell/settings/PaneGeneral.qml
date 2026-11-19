import QtQuick
import "T.js" as T

Column {
    property Item view
    spacing: 18
    Hero {
        icon: T.icon("preferences-system")
        tint: "#8e8e93"
        title: "General"
        text: "Manage your overall setup and preferences for this computer, such as software updates and storage, and find out about it."
    }
    Card {
        Repeater {
            model: view ? view.subpanes : []
            SRow {
                required property var modelData
                title: modelData.title
                icon: modelData.icon
                iconColor: modelData.tint
                chevron: true
                onClicked: view.go(modelData.id)
            }
        }
    }
}
