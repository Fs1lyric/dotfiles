import QtQuick
import "T.js" as T

// One wallpaper choice as Tahoe draws it: a rounded 16:10 picture (or solid colour), and when it is the
// current wallpaper an accent ring with a small gap around it. `glyph` lays an icon over the tile.
Item {
    id: tile
    property url source
    property color fill: "transparent"
    property bool selected: false
    property color accent: "#0a84ff"
    property url glyph
    property real r: 9
    signal clicked()

    height: Math.round(width * 10 / 16)

    Rectangle {   // selection ring
        anchors.fill: parent
        anchors.margins: -4
        radius: tile.r + 4
        color: "transparent"
        border.width: 3
        border.color: tile.accent
        visible: tile.selected
    }
    Rectangle {
        anchors.fill: parent
        radius: tile.r
        color: tile.source.toString() ? "#2a2a2c" : tile.fill
    }
    Canvas {   // the picture clipped to the rounded tile (works on every scene-graph backend)
        id: cv
        anchors.fill: parent
        visible: tile.source.toString() !== ""
        readonly property string src: tile.source.toString()
        onSrcChanged: if (src) { if (isImageLoaded(src)) requestPaint(); else loadImage(src) }
        onImageLoaded: requestPaint()
        onWidthChanged: requestPaint()
        Component.onCompleted: if (src) loadImage(src)
        onPaint: {
            const c = getContext("2d");
            c.reset();
            if (!src || !isImageLoaded(src)) return;
            const w = width, h = height, r = tile.r;
            c.beginPath();
            c.moveTo(r, 0); c.arcTo(w, 0, w, h, r); c.arcTo(w, h, 0, h, r); c.arcTo(0, h, 0, 0, r); c.arcTo(0, 0, w, 0, r);
            c.closePath();
            c.clip();
            // thumbnails are already 16:9; crop to the tile's 16:10 from the centre
            const im = c.createImageData(src);
            const iw = im.width || 400, ih = im.height || 225;
            const s = Math.max(w / iw, h / ih);
            c.drawImage(src, (w - iw * s) / 2, (h - ih * s) / 2, iw * s, ih * s);
        }
    }
    Rectangle {   // hairline so dark pictures and black still read as tiles
        anchors.fill: parent
        radius: tile.r
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.08)
    }
    Rectangle {
        visible: tile.glyph.toString() !== ""
        anchors.centerIn: parent
        width: 34; height: 34; radius: 17
        color: Qt.rgba(0, 0, 0, 0.62)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.18)
        Image { anchors.centerIn: parent; width: 18; height: 18; sourceSize: Qt.size(32, 32); source: tile.glyph }
    }
    Rectangle {
        anchors.fill: parent
        radius: tile.r
        color: Qt.rgba(0, 0, 0, ma.pressed ? 0.25 : 0)
    }
    MouseArea { id: ma; anchors.fill: parent; onClicked: tile.clicked() }
}
