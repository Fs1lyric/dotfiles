import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Full-screen wallpaper switcher (Super+Ctrl+Space).
//   `qs -c lyric ipc call wallpaper toggle`
// The screen behind turns into a preview of the selected wallpaper; a carousel runs along the middle.
// Left/Right (or H/L, wheel) browse, Enter or click sets it, Ctrl+R random, type to filter,
// Backspace edits the filter, Escape clears the filter, then closes.
// The list comes from `lyric-menu-list wallpapers`; setting goes through `lyric-shell wallpaper set`.
PanelWindow {
    id: picker

    readonly property bool shown: Panels.open === "wallpaper"
    readonly property string walls: Quickshell.env("HOME") + "/Wallpapers for desktop"
    property var all: []          // { name, path, thumb, current }
    property string filter: ""
    readonly property var results: {
        const f = filter.toLowerCase();
        return f ? all.filter(w => w.name.toLowerCase().includes(f)) : all;
    }
    property int selected: 0
    readonly property var pick: results[selected] ?? null

    screen: Panels.screen ?? Quickshell.screens[0]
    visible: shown || stage.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusiveZone: -1
    WlrLayershell.namespace: "qs-lyric-wallpaper"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function toggle() {
        if (!shown) { filter = ""; lister.running = true; }
        Panels.toggle("wallpaper");
    }
    function move(d) {
        if (results.length) selected = (selected + d + results.length) % results.length;
    }
    function apply(w) {
        if (!w) return;
        setter.command = ["lyric-shell", "wallpaper", "set", w.path];
        setter.running = true;
        all = all.map(x => Object.assign({}, x, { current: x.path === w.path }));
        Panels.close();
    }
    onFilterChanged: selected = 0
    onShownChanged: if (shown) Qt.callLater(() => keys.forceActiveFocus())

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { picker.toggle() }
    }

    Process {
        id: lister
        command: ["lyric-menu-list", "wallpapers"]
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = text.split("\n").filter(l => l).map(l => {
                    const [name, , current, thumb] = l.split("\t");
                    const file = thumb.split("/").pop().replace(/\.jpg$/, "");
                    return { name, path: picker.walls + "/" + file, thumb, current: current === "1" };
                });
                picker.all = rows;
                const i = rows.findIndex(w => w.current);
                picker.selected = i < 0 ? 0 : i;
                strip.positionViewAtIndex(picker.selected, ListView.Center);
            }
        }
    }
    Process { id: setter }

    Item {
        id: stage
        anchors.fill: parent
        opacity: picker.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        // Preview: the selected wallpaper fills the screen, dimmed so the carousel reads.
        Rectangle { anchors.fill: parent; color: Theme.background }
        Image {
            id: backdrop
            anchors.fill: parent
            source: picker.pick ? "file://" + picker.pick.path : ""
            sourceSize { width: 1920; height: 1080 }
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.alpha(Theme.background, 0.35) }
                GradientStop { position: 0.5; color: Theme.alpha(Theme.background, 0.70) }
                GradientStop { position: 1.0; color: Theme.alpha(Theme.background, 0.35) }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: Panels.close() }

        Item {
            id: keys
            focus: true
            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (e.key === Qt.Key_Escape) { if (picker.filter) picker.filter = ""; else Panels.close(); }
                else if (e.key === Qt.Key_Left || (ctrl && e.key === Qt.Key_K)) picker.move(-1);
                else if (e.key === Qt.Key_Right || (ctrl && e.key === Qt.Key_J)) picker.move(1);
                else if (e.key === Qt.Key_Home) picker.selected = 0;
                else if (e.key === Qt.Key_End) picker.selected = Math.max(0, picker.results.length - 1);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) picker.apply(picker.pick);
                else if (ctrl && e.key === Qt.Key_R) {
                    if (picker.results.length > 1) {
                        let i; do i = Math.floor(Math.random() * picker.results.length); while (i === picker.selected);
                        picker.selected = i;
                    }
                }
                else if (e.key === Qt.Key_Backspace) picker.filter = picker.filter.slice(0, -1);
                else if (!ctrl && e.text && e.text.trim()) picker.filter += e.text;
                else return;
                e.accepted = true;
            }
        }

        // Heading: Mond face, then the file name and position.
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: strip.top; bottomMargin: 36 }
            spacing: 10
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "WALLPAPER"
                font { family: "Anurati"; pixelSize: 30; letterSpacing: 14 }
                color: Theme.foreground
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: picker.pick ? picker.pick.name + (picker.pick.current ? "  [current]" : "") : picker.filter ? "no match" : "loading"
                font { family: "Quicksand"; pixelSize: 15; weight: Font.Light }
                color: Theme.alpha(Theme.foreground, 0.85)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: (picker.results.length ? picker.selected + 1 : 0) + " / " + picker.results.length
                    + (picker.filter ? "   filter: " + picker.filter : "")
                font { family: Theme.font; pixelSize: 11 }
                color: Theme.alpha(Theme.foreground, Theme.hint)
            }
        }

        // The carousel: current one big and centred, neighbours smaller and faded.
        ListView {
            id: strip
            readonly property int bigW: Math.round(Math.min(picker.width * 0.42, 820))
            readonly property int smallW: Math.round(bigW * 0.52)
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: Math.round(bigW * 9 / 16) + 8
            orientation: ListView.Horizontal
            spacing: 18
            model: picker.results
            currentIndex: picker.selected
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: (width - bigW) / 2
            preferredHighlightEnd: (width + bigW) / 2
            highlightMoveDuration: 220
            cacheBuffer: 2000
            boundsBehavior: Flickable.StopAtBounds
            interactive: false
            onCurrentIndexChanged: if (currentIndex !== picker.selected) picker.selected = currentIndex

            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem
                width: current ? strip.bigW : strip.smallW
                height: strip.height
                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: Math.round(width * 9 / 16)
                    color: Theme.alpha(Theme.background, 0.6)
                    border.width: tile.current ? 2 : 1
                    border.color: Theme.alpha(Theme.foreground, tile.current ? 1 : 0.2)
                    opacity: tile.current ? 1 : 0.55
                    Behavior on opacity { NumberAnimation { duration: 220 } }

                    Image {
                        anchors { fill: parent; margins: tile.current ? 5 : 1 }
                        // Big tile decodes the real file; the rest use the cached 400x225 thumbnails.
                        source: tile.current ? "file://" + tile.modelData.path : "file://" + tile.modelData.thumb
                        sourceSize { width: tile.current ? 1280 : 400; height: tile.current ? 720 : 225 }
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                    }
                    // Small white marker on the wallpaper that is set now.
                    Rectangle {
                        visible: tile.modelData.current
                        anchors { left: parent.left; bottom: parent.bottom; margins: 10 }
                        width: 22; height: 2
                        color: Theme.foreground
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tile.current ? picker.apply(tile.modelData) : (picker.selected = tile.index)
                    }
                }
            }

            WheelHandler {
                onWheel: e => picker.move((e.angleDelta.y || e.angleDelta.x) > 0 ? -1 : 1)
            }
        }

        Text {
            anchors { horizontalCenter: parent.horizontalCenter; top: strip.bottom; topMargin: 36 }
            text: "← → browse   enter set   ctrl+r random   type to filter   esc close"
            font { family: Theme.font; pixelSize: 11 }
            color: Theme.alpha(Theme.foreground, Theme.hint)
        }
    }
}
