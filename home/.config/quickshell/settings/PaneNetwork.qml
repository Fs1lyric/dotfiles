import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.network || null : null
    spacing: 18

    Card {
        Repeater {
            model: pane.d ? pane.d.devices.filter(x => x.kind !== "VPN") : []
            Service { }
        }
    }
    Card {
        header: "VPN"
        visible: !!(pane.d && pane.d.devices.some(x => x.kind === "VPN"))
        Repeater {
            model: pane.d ? pane.d.devices.filter(x => x.kind === "VPN") : []
            Service { }
        }
    }
    component Service: SRow {
        required property var modelData
        title: modelData.kind === "VPN" ? modelData.connection : modelData.kind
        icon: T.icon(modelData.kind === "VPN" ? "network-vpn" : modelData.kind === "Wi-Fi" ? "network-wireless" : "network-wired")
        iconColor: "#0a84ff"
        minHeight: 48
        subtitle: (modelData.connected ? "Connected" : "Not Connected") + (modelData.ip ? " · " + modelData.ip : "")
                  + (modelData.kind !== "VPN" ? " · " + modelData.device : "")
        Rectangle { width: 8; height: 8; radius: 4; color: modelData.connected ? T.green : T.faint }
    }
}
