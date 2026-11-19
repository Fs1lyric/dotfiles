import QtQuick
import "T.js" as T

// General > Storage: the startup disk's bar, used vs available.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.storage || null : null
    readonly property var about: view ? view.store.about || {} : {}
    spacing: 18
    Card {
        Item {
            width: parent.width
            height: 96
            Text { x: 16; y: 14; text: pane.about.disk || "Startup Disk"; color: T.ink; font.family: T.font
                   font.pixelSize: 13; font.weight: Font.DemiBold }
            Text { anchors.right: parent.right; anchors.rightMargin: 16; y: 14
                   text: pane.d ? T.bytes(pane.d.used) + " of " + T.bytes(pane.d.total) + " used" : ""
                   color: T.dim; font.family: T.font; font.pixelSize: 12 }
            Rectangle {
                x: 16; y: 40
                width: parent.width - 32
                height: 22
                radius: 6
                color: Qt.rgba(1, 1, 1, 0.1)
                clip: true
                Rectangle { width: pane.d ? parent.width * pane.d.used / pane.d.total : 0; height: parent.height
                            radius: 6; color: view ? view.accent : "#0a84ff" }
            }
            Row {
                x: 16; y: 72
                spacing: 14
                Rectangle { width: 9; height: 9; radius: 4.5; y: 3; color: view ? view.accent : "#0a84ff" }
                Text { text: "Used"; color: T.dim; font.family: T.font; font.pixelSize: 11 }
                Rectangle { width: 9; height: 9; radius: 4.5; y: 3; color: Qt.rgba(1, 1, 1, 0.25) }
                Text { text: pane.d ? T.bytes(pane.d.free) + " available" : ""; color: T.dim; font.family: T.font; font.pixelSize: 11 }
            }
        }
    }
}
