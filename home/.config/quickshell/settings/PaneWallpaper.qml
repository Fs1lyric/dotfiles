import QtQuick
import "T.js" as T

// macOS Tahoe Wallpaper pane: the current wallpaper with how it fills the screen, then the picture folder
// (Shuffle tile first) and solid Colors, one row each until "Show All". Backed by lyric-shell + awww.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.wallpaper || null : null
    readonly property var walls: d ? d.walls : []
    readonly property var cur: walls.find(w => w.current) || null
    readonly property string solid: d ? d.color : ""
    readonly property bool shuffling: d ? d.shuffle > 0 : false
    readonly property color accent: view ? view.accent : "#0a84ff"
    readonly property int cols: 5
    readonly property real cell: Math.floor((width - 4 - gap * (cols - 1)) / cols)
    readonly property int gap: 14
    property bool allPictures: false
    property bool allColors: false
    spacing: 18

    // macOS's solid colours (Sequoia/Tahoe "Colors" section).
    readonly property var colors: [
        ["000000", "Black"], ["1c1c1e", "Space Gray"], ["48484a", "Graphite"], ["8e8e93", "Gray"],
        ["d1d1d6", "Silver"], ["f2f2f7", "White"], ["e8dcc8", "Stone"], ["c9a26b", "Gold"],
        ["1e3a5f", "Midnight"], ["2f6fb5", "Blue"], ["2a8c8c", "Teal"], ["3d7a46", "Green"],
        ["d6a228", "Yellow"], ["c8642d", "Orange"], ["b23a3a", "Red"], ["c9849f", "Pink"], ["6f4a8e", "Purple"]]
    readonly property var colorName: { const o = {}; colors.forEach(c => o[c[0]] = c[1]); return o }

    readonly property var fits: [{ label: "Fill Screen", value: "crop" }, { label: "Fit to Screen", value: "fit" },
                                 { label: "Stretch to Fill Screen", value: "stretch" }, { label: "Center Image", value: "no" }]
    readonly property var shuffles: [{ label: "Every 5 minutes", value: 300 }, { label: "Every 15 minutes", value: 900 },
                                     { label: "Every 30 minutes", value: 1800 }, { label: "Every hour", value: 3600 },
                                     { label: "Every day", value: 86400 }]

    function set(k, v) { view.act(["wallpaper", k, String(v)]) }

    // ---- current wallpaper ------------------------------------------------------------------
    Card {
        Item {
            width: parent.width
            height: 150
            WallTile {
                id: hero
                x: 14; y: 14
                width: 196
                r: 10
                source: !pane.solid && pane.cur ? "file://" + pane.cur.thumb : ""
                fill: pane.solid ? "#" + pane.solid : "#000"
            }
            Column {
                x: hero.x + hero.width + 18
                y: 18
                width: parent.width - x - 14
                spacing: 10
                Text {
                    width: parent.width
                    text: pane.shuffling ? "Shuffle"
                        : pane.solid ? (pane.colorName[pane.solid] || "#" + pane.solid.toUpperCase())
                        : pane.cur ? pane.cur.name : "Wallpaper"
                    elide: Text.ElideRight
                    color: T.ink; font.family: T.font; font.pixelSize: 15; font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: pane.shuffling ? (pane.d?.folder ?? "") + (pane.cur ? " · now " + pane.cur.name : "")
                        : pane.solid ? "Color" : pane.d ? pane.d.folder : ""
                    elide: Text.ElideRight
                    color: T.dim; font.family: T.font; font.pixelSize: 11
                }
                Row {
                    visible: !pane.solid
                    spacing: 8
                    x: -8
                    PopUp {
                        options: pane.fits
                        value: pane.d ? pane.d.fit : "crop"
                        onPicked: v => pane.set("fit", v)
                    }
                    Rectangle {   // colour well: what fills the screen around a fitted/centred picture
                        visible: pane.d && (pane.d.fit === "fit" || pane.d.fit === "no")
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36; height: 20; radius: 6
                        color: T.control
                        Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 4
                                    color: "#" + (pane.d?.fill ?? "000000")
                                    border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.15) }
                        MouseArea { anchors.fill: parent; onClicked: pane.set("fill", "pick") }
                    }
                }
                Row {
                    visible: pane.shuffling
                    x: -8
                    PopUp {
                        options: pane.shuffles
                        value: pane.d ? pane.d.shuffle : 0
                        onPicked: v => pane.set("shuffle", v)
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        spacing: 8
        PushButton { label: "Add Photo…"; onClicked: pane.set("add", "photo") }
    }

    // ---- sections -----------------------------------------------------------------------------
    component Section: Column {
        id: sec
        property string title
        property int total
        property bool expanded
        signal toggle()
        default property alias tiles: flow.data
        width: pane.width
        spacing: 12
        Item {
            width: parent.width
            height: 22
            Text { anchors.verticalCenter: parent.verticalCenter; x: 2; text: sec.title
                   color: T.ink; font.family: T.font; font.pixelSize: 13; font.weight: Font.DemiBold }
            Rectangle {
                visible: sec.total > pane.cols
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 22; radius: 11
                width: more.implicitWidth + 20
                color: mm.pressed ? Qt.rgba(1, 1, 1, 0.2) : T.control
                Text { id: more; anchors.centerIn: parent
                       text: sec.expanded ? "Show Fewer" : "Show All (" + sec.total + ")"
                       color: T.ink; font.family: T.font; font.pixelSize: 12 }
                MouseArea { id: mm; anchors.fill: parent; onClicked: sec.toggle() }
            }
        }
        Flow {
            id: flow
            x: 2
            width: parent.width - 4
            spacing: pane.gap
        }
    }

    Section {
        title: pane.d ? pane.d.folder : "Pictures"
        total: pane.walls.length + 1
        expanded: pane.allPictures
        onToggle: pane.allPictures = !pane.allPictures
        WallTile {
            width: pane.cell
            source: pane.walls.length ? "file://" + (pane.cur || pane.walls[0]).thumb : ""
            glyph: T.icon("shuffle")
            selected: pane.shuffling
            accent: pane.accent
            onClicked: if (!pane.shuffling) pane.set("shuffle", 3600)
        }
        Repeater {
            model: pane.allPictures ? pane.walls : pane.walls.slice(0, pane.cols - 1)
            WallTile {
                required property var modelData
                width: pane.cell
                source: "file://" + modelData.thumb
                selected: modelData.current && !pane.solid && !pane.shuffling
                accent: pane.accent
                onClicked: pane.set("path", modelData.path)
            }
        }
    }

    Section {
        title: "Colors"
        total: pane.colors.length + 1
        expanded: pane.allColors
        onToggle: pane.allColors = !pane.allColors
        Repeater {
            model: pane.allColors ? pane.colors : pane.colors.slice(0, pane.cols - 1)
            WallTile {
                required property var modelData
                width: pane.cell
                fill: "#" + modelData[0]
                selected: pane.solid === modelData[0]
                accent: pane.accent
                onClicked: pane.set("color", modelData[0])
            }
        }
        WallTile {   // custom colour
            width: pane.cell
            fill: Qt.rgba(1, 1, 1, 0.06)
            glyph: T.icon("plus")
            selected: pane.solid !== "" && !pane.colorName[pane.solid]
            accent: pane.accent
            onClicked: pane.set("color", "pick")
        }
    }
}
