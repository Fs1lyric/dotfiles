import QtQuick
import "T.js" as T

// General > Software Update: what pacman's last sync knows is out of date; Update Now runs
// `lyric-pkg update` (yay -Syu) in a terminal.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.update || null : null
    spacing: 18
    Card {
        SRow {
            title: !pane.d ? "Checking for updates…"
                 : pane.d.count ? pane.d.count + (pane.d.count === 1 ? " update is" : " updates are") + " available"
                 : "Your system is up to date"
            subtitle: !pane.d ? "" : pane.d.count ? "Packages from the last sync, upgraded with yay -Syu."
                                                   : "Archy — as of the last package sync."
            icon: T.icon("system-software-update")
            iconColor: "#8e8e93"
            minHeight: 56
            PushButton { label: pane.d && pane.d.count ? "Update Now" : "Check Now"; primary: !!(pane.d && pane.d.count)
                         accent: view ? view.accent : "#0a84ff"; onClicked: view.act(["update", "now"]) }
        }
    }
    Card {
        visible: !!(pane.d && pane.d.count)
        header: "Updates"
        Repeater {
            model: pane.d ? pane.d.packages.slice(0, 60) : []
            SRow { required property var modelData; title: modelData; minHeight: 30 }
        }
        footer: pane.d && pane.d.count > 60 ? "and " + (pane.d.count - 60) + " more" : ""
    }
}
