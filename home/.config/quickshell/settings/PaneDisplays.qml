import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.displays || null : null
    spacing: 18

    Repeater {
        model: pane.d ? pane.d.monitors : []
        Column {
            id: mon
            required property var modelData
            width: pane.width
            spacing: 18
            Rectangle {   // the display, as Tahoe draws it at the top of the pane
                width: parent.width
                height: 170
                radius: 12
                color: T.card
                border.width: 1
                border.color: T.cardBorder
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 170; height: 170 * 9 / 16 - 10; radius: 6
                        border.width: 3; border.color: "#e8e8e8"
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#3a8dff" }
                            GradientStop { position: 1; color: "#1747b8" }
                        }
                    }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: mon.modelData.model || mon.modelData.name
                           color: T.ink; font.family: T.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: mon.modelData.name + " · " + mon.modelData.resolution
                           color: T.dim; font.family: T.font; font.pixelSize: 11 }
                }
            }
            Card {
                SRow {
                    title: "Resolution"
                    PopUp {
                        options: mon.modelData.resolutions.map(r => ({ label: r.replace("x", " × "), value: r }))
                        value: mon.modelData.resolution
                        onPicked: v => view.act(["displays", "mode", mon.modelData.name, v + "@" + mon.modelData.rates[v][0]])
                    }
                }
                SRow {
                    title: "Refresh rate"
                    PopUp {
                        options: (mon.modelData.rates[mon.modelData.resolution] || []).map(r => ({ label: Math.round(r) === +r ? Math.round(r) + " Hertz" : r + " Hertz", value: r }))
                        value: mon.modelData.refresh
                        onPicked: v => view.act(["displays", "mode", mon.modelData.name, mon.modelData.resolution + "@" + v])
                    }
                }
                SRow {
                    title: "Scale"
                    subtitle: "Larger text and controls at higher scales."
                    PopUp {
                        options: mon.modelData.scales.map(s => ({ label: Math.round(s * 100) + "%", value: s }))
                        value: mon.modelData.scale
                        onPicked: v => view.act(["displays", "scale", mon.modelData.name, String(v)])
                    }
                }
            }
        }
    }
}
