import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.bluetooth || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    spacing: 18

    Hero {
        icon: T.icon("bluetooth"); tint: "#0a84ff"; title: "Bluetooth"
        text: "Connect to accessories you can use for activities such as streaming music, typing and gaming."
    }
    Card {
        SRow {
            title: "Bluetooth"
            icon: T.icon("bluetooth"); iconColor: "#0a84ff"
            subtitle: !pane.d ? "" : !pane.d.present ? "Bluetooth is not available (no adapter, or the bluetooth service is off)"
                    : pane.d.powered ? "Now discoverable as “" + pane.d.name + "”." : ""
            Toggle { checked: !!(pane.d && pane.d.powered); enabled_: !!(pane.d && pane.d.present); accent: pane.accent
                     onToggled: on => view.act(["bluetooth", "power", on ? "on" : "off"]) }
        }
    }
    Card {
        visible: !!(pane.d && pane.d.powered)
        header: "My Devices"
        SRow { visible: !!(pane.d && pane.d.devices.length === 0); title: "No paired devices"; dimmed: true }
        Repeater {
            model: pane.d ? pane.d.devices : []
            SRow {
                id: r
                required property var modelData
                title: modelData.name
                subtitle: modelData.connected ? "Connected" : "Not Connected"
                PushButton { label: r.modelData.connected ? "Disconnect" : "Connect"
                             onClicked: view.act(["bluetooth", r.modelData.connected ? "disconnect" : "connect", r.modelData.mac]) }
            }
        }
    }
}
