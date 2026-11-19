import QtQuick
import Qt5Compat.GraphicalEffects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

// One notification: app name in the Mond face, icon, summary, body and action
// buttons. Used for the popups and for the history list in the control center.
// Mono like the launcher: a 2px white bar marks the hovered card, red only for critical.
Rectangle {
    id: card

    required property Notification notification
    // Popups time out; history cards stay put.
    property bool popup: true

    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property var actions: notification.actions.filter(a => a.identifier !== "default")
    readonly property bool hovered: hover.containsMouse

    implicitHeight: body.implicitHeight + 28
    color: popup ? Theme.alpha(Theme.background, Theme.panelGlass)
                 : Theme.alpha(Theme.foreground, hovered ? 0.05 : 0.02)
    border.width: 1
    border.color: critical ? Theme.alpha(Theme.red, 0.7) : Theme.alpha(Theme.foreground, popup ? Theme.outline : 0.08)
    Behavior on color { ColorAnimation { duration: 90 } }

    Timer {
        running: card.popup && !card.critical && !card.hovered
        interval: card.notification.expireTimeout > 0 ? card.notification.expireTimeout : 6000
        onTriggered: Notifs.dismissPopup(card.notification)
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const main = card.notification.actions.find(a => a.identifier === "default");
            if (main) main.invoke();
            if (card.popup) Notifs.dismissPopup(card.notification);
        }
    }

    Rectangle {
        width: 2
        height: parent.height
        color: card.critical ? Theme.red : Theme.foreground
        visible: card.critical || card.hovered
    }

    RowLayout {
        id: body
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; leftMargin: 16 }
        spacing: 14

        // App icons are drawn in greyscale so they sit in the palette; pictures keep their colour.
        IconImage {
            id: icon
            // notify-send -i hands themed icons over as image://icon/..., which are icons, not pictures.
            readonly property bool isPicture: card.notification.image !== "" && !card.notification.image.startsWith("image://icon/")
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 2
            implicitSize: 34
            visible: source != ""
            source: card.notification.image !== "" ? card.notification.image
                : card.notification.appIcon !== "" ? Quickshell.iconPath(card.notification.appIcon, true) : ""
            layer.enabled: !isPicture
            layer.effect: Desaturate { desaturation: 1 }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: Theme.mond(card.notification.appName) || "NOTICE"
                    elide: Text.ElideRight
                    font { family: "Anurati"; pixelSize: 9; letterSpacing: 3 }
                    color: Theme.alpha(card.critical ? Theme.red : Theme.foreground, 0.5)
                }
                Text {
                    text: "×"
                    font { family: Theme.font; pixelSize: 14 }
                    color: Theme.alpha(Theme.foreground, close.containsMouse ? 1 : Theme.hint)
                    MouseArea {
                        id: close
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.notification.dismiss()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: card.notification.summary
                elide: Text.ElideRight
                font { family: "Quicksand"; pixelSize: 15; weight: Font.Medium }
                color: Theme.foreground
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.notification.body
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                lineHeight: 1.1
                font { family: "Quicksand"; pixelSize: 13 }
                color: Theme.alpha(Theme.foreground, 0.68)
            }

            Row {
                visible: card.actions.length > 0
                topPadding: 6
                spacing: 6
                Repeater {
                    model: card.actions
                    delegate: Rectangle {
                        required property NotificationAction modelData
                        width: label.implicitWidth + 22
                        height: 26
                        color: Theme.alpha(Theme.foreground, act.containsMouse ? 0.08 : 0)
                        border.width: 1
                        border.color: Theme.alpha(Theme.foreground, act.containsMouse ? 0.8 : 0.22)
                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: modelData.text.toLowerCase()
                            font { family: Theme.font; pixelSize: 11 }
                            color: Theme.foreground
                        }
                        MouseArea {
                            id: act
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
