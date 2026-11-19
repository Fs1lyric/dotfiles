import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.energy || null : null
    readonly property var names: ({ "power-saver": "Low Power", "balanced": "Automatic", "performance": "High Power" })
    spacing: 18

    Hero {
        icon: T.icon("bolt"); tint: "#30b94d"; title: "Energy"
        text: "Choose how this computer balances performance against power use."
    }
    Card {
        SRow {
            title: "Energy Mode"
            subtitle: !pane.d ? "" : pane.d.profile === "performance" ? "Runs at full speed all the time."
                    : pane.d.profile === "power-saver" ? "Reduces energy use and fan noise." : "Balances performance and energy use."
            PopUp {
                options: pane.d ? pane.d.profiles.map(p => ({ label: pane.names[p] || p, value: p })) : []
                value: pane.d ? pane.d.profile : ""
                onPicked: v => view.act(["energy", "profile", v])
            }
        }
    }
}
