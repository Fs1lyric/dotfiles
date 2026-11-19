import QtQuick
import "T.js" as T

// Output & Input like Tahoe: a segmented Output/Input switch, the device list (the default one is
// selected), then the volume slider with Mute for the selected device. Volumes go through wpctl.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.sound || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    property string tab: "outputs"
    readonly property var list: d ? d[tab] : []
    readonly property var sel: list.find(x => x.default) || list[0] || null
    spacing: 18

    Card {
        header: "Output & Input"
        Item {
            width: parent.width
            height: 46
            Rectangle {   // segmented control
                anchors.centerIn: parent
                width: 200; height: 26; radius: 13
                color: T.field
                Rectangle {
                    x: pane.tab === "outputs" ? 2 : parent.width / 2
                    y: 2; width: parent.width / 2 - 2; height: parent.height - 4; radius: 11
                    color: Qt.rgba(1, 1, 1, 0.18)
                    Behavior on x { NumberAnimation { duration: 140 } }
                }
                Row {
                    anchors.fill: parent
                    Repeater {
                        model: [["outputs", "Output"], ["inputs", "Input"]]
                        Item {
                            required property var modelData
                            width: 100; height: 26
                            Text { anchors.centerIn: parent; text: parent.modelData[1]; color: T.ink
                                   font.family: T.font; font.pixelSize: 12; font.weight: Font.Medium }
                            MouseArea { anchors.fill: parent; onClicked: pane.tab = parent.modelData[0] }
                        }
                    }
                }
            }
        }
        Repeater {
            model: pane.list
            SRow {
                id: dev
                required property var modelData
                title: modelData.name
                subtitle: pane.tab === "outputs" ? "Speakers" : "Microphone"
                icon: T.icon(pane.tab === "outputs" ? "audio-volume-high" : "audio-input-microphone")
                iconColor: modelData.default ? pane.accent : "#8e8e93"
                clickable: !modelData.default
                onClicked: view.act(["sound", "default", String(modelData.id)])
                Text { visible: dev.modelData.default; text: "✓"; color: pane.accent; font.pixelSize: 14; font.weight: Font.Bold }
            }
        }
        SRow { visible: pane.list.length === 0; title: "No devices found"; dimmed: true }
    }
    Card {
        visible: !!pane.sel
        SRow {
            title: pane.tab === "outputs" ? "Output volume" : "Input volume"
            MSlider {
                width: 220
                accent: pane.accent
                value: pane.sel ? pane.sel.volume : 0
                onMoved: v => view.act(["sound", "volume", String(pane.sel.id), v.toFixed(2)])
                onReleased: v => view.act(["sound", "volume", String(pane.sel.id), v.toFixed(2)])
            }
            Text { text: "Mute"; color: T.ink; font.family: T.font; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
            Toggle { checked: !!(pane.sel && pane.sel.muted); accent: pane.accent; anchors.verticalCenter: parent.verticalCenter
                     onToggled: on => view.act(["sound", "mute", String(pane.sel.id), on ? "on" : "off"]) }
        }
    }
}
