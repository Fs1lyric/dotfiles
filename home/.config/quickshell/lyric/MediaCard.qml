import QtQuick
import Qt5Compat.GraphicalEffects
import QtQuick.Layouts

// Now playing: greyscale cover, title, artist and transport buttons for Media.player.
Rectangle {
    id: media

    readonly property var player: Media.player

    implicitHeight: 76
    color: "transparent"
    border.width: 1
    border.color: Theme.alpha(Theme.foreground, Theme.outline)

    RowLayout {
        anchors { fill: parent; margins: 10 }
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 56; Layout.preferredHeight: 56
            color: Theme.alpha(Theme.foreground, 0.06)
            clip: true
            Text {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "󰎆"
                font { family: Theme.font; pixelSize: 22 }
                color: Theme.alpha(Theme.foreground, 0.5)
            }
            Image {
                id: art
                anchors.fill: parent
                source: media.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize { width: 112; height: 112 }
                layer.enabled: true
                layer.effect: Desaturate { desaturation: 1 }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: media.player?.trackTitle || media.player?.identity || ""
                elide: Text.ElideRight
                font { family: "Quicksand"; pixelSize: 14; weight: Font.Medium }
                color: Theme.foreground
            }
            Text {
                Layout.fillWidth: true
                text: media.player?.trackArtist || media.player?.identity || ""
                elide: Text.ElideRight
                font { family: "Quicksand"; pixelSize: 12 }
                color: Theme.alpha(Theme.foreground, 0.55)
            }
        }

        Repeater {
            model: [
                { icon: "󰒮", on: () => media.player?.previous(), enabled: media.player?.canGoPrevious ?? false },
                { icon: media.player?.isPlaying ? "󰏤" : "󰐊", on: () => media.player?.togglePlaying(), enabled: media.player?.canTogglePlaying ?? false },
                { icon: "󰒭", on: () => media.player?.next(), enabled: media.player?.canGoNext ?? false }
            ]
            delegate: Text {
                required property var modelData
                text: modelData.icon
                opacity: modelData.enabled ? 1 : 0.35
                font { family: Theme.font; pixelSize: 18 }
                color: Theme.alpha(Theme.foreground, btn.containsMouse ? 1 : 0.7)
                MouseArea { id: btn; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; onClicked: if (parent.modelData.enabled) parent.modelData.on() }
            }
        }
    }
}
