import QtQuick
import "T.js" as T

// General > About: the computer picture and name, then spec rows like Tahoe's About pane.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.about || {} : {}
    spacing: 18

    Column {
        width: parent.width
        spacing: 4
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 150
            height: 110
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(300, 220)
            source: T.icon("computer-big")
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: (pane.d.os || "Archy"); color: T.ink
               font.family: T.font; font.pixelSize: 22; font.weight: Font.Bold }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: pane.d.model || ""; color: T.dim
               font.family: T.font; font.pixelSize: 12 }
    }
    Card {
        Repeater {
            model: [["Name", pane.d.host], ["Chip", pane.d.cpu], ["Graphics", pane.d.gpu], ["Memory", pane.d.memory],
                    ["Startup disk", pane.d.disk], ["Kernel", pane.d.kernel],
                    ["Uptime", pane.d.uptime ? Math.floor(pane.d.uptime / 3600) + " h " + Math.floor(pane.d.uptime % 3600 / 60) + " min" : ""]]
            SRow {
                id: r
                required property var modelData
                visible: !!modelData[1]
                title: modelData[0]
                minHeight: 34
                Text { text: r.modelData[1] || ""; color: T.dim; font.family: T.font; font.pixelSize: 13 }
            }
        }
    }
}
