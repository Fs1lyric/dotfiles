import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.wifi || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    property string asking: ""          // SSID waiting for a password
    spacing: 18

    Hero {
        icon: T.icon("network-wireless"); tint: "#0a84ff"; title: "Wi-Fi"
        text: "Set up Wi-Fi to wirelessly connect this computer to the internet. Turn on Wi-Fi, then choose a network to join."
    }
    Card {
        SRow {
            title: "Wi-Fi"
            icon: T.icon("network-wireless"); iconColor: "#0a84ff"
            subtitle: pane.d && !pane.d.hardware ? "No Wi-Fi hardware installed" : ""
            Toggle { checked: !!(pane.d && pane.d.enabled && pane.d.hardware); accent: pane.accent
                     enabled_: !!(pane.d && pane.d.hardware); onToggled: on => view.act(["wifi", "power", on ? "on" : "off"]) }
        }
        Repeater {
            model: pane.d ? pane.d.networks.filter(n => n.active) : []
            SRow {
                required property var modelData
                title: modelData.ssid
                subtitle: "Connected"
                Bars { level: modelData.signal }
                PushButton { label: "Disconnect"; onClicked: view.act(["wifi", "disconnect"]) }
            }
        }
    }
    Card {
        visible: !!(pane.d && pane.d.networks.some(n => !n.active))
        header: "Other Networks"
        Repeater {
            model: pane.d ? pane.d.networks.filter(n => !n.active) : []
            Column {
                id: net
                required property var modelData
                width: parent.width
                SRow {
                    title: net.modelData.ssid
                    clickable: true
                    onClicked: net.modelData.secure ? pane.asking = net.modelData.ssid : view.act(["wifi", "connect", net.modelData.ssid])
                    Text { visible: net.modelData.secure; text: "🔒︎"; color: T.dim; font.pixelSize: 11 }
                    Bars { level: net.modelData.signal }
                }
                SRow {
                    visible: pane.asking === net.modelData.ssid
                    title: "Password"
                    Rectangle {
                        width: 180; height: 22; radius: 6; color: T.field
                        TextInput {
                            id: pw
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password; color: T.ink; font.family: T.font; font.pixelSize: 13; clip: true
                            onAccepted: join.clicked()
                        }
                    }
                    PushButton { id: join; label: "Join"; primary: true; accent: pane.accent
                                 onClicked: { view.act(["wifi", "connect", net.modelData.ssid, pw.text]); pw.text = ""; pane.asking = "" } }
                }
            }
        }
    }

    component Bars: Row {   // Wi-Fi strength, three arcs approximated as bars
        property int level
        spacing: 2
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        Repeater {
            model: 3
            Rectangle {
                required property int index
                width: 3; height: 5 + index * 3; radius: 1
                anchors.bottom: parent.bottom
                color: parent.level > index * 33 ? T.ink : T.faint
            }
        }
    }
}
