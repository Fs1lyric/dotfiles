import QtQuick
import "T.js" as T

// hypridle timeouts, written as a marked block in ~/.config/hypr/hypridle.conf.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.lockscreen || null : null
    readonly property var opts: d ? d.choices.map(s => ({ label: T.duration(s), value: s })) : []
    spacing: 18

    Card {
        footer: "Stay Awake in Control Center pauses both while it is on."
        SRow {
            title: "Turn display off when inactive"
            PopUp { options: pane.opts; value: pane.d ? pane.d.display : 0; onPicked: v => view.act(["lockscreen", "display", String(v)]) }
        }
        SRow {
            title: "Lock screen when inactive"
            subtitle: "Your password is required to unlock."
            PopUp { options: pane.opts; value: pane.d ? pane.d.lock : 0; onPicked: v => view.act(["lockscreen", "lock", String(v)]) }
        }
    }
}
