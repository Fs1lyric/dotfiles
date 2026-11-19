import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Full-screen session menu: lock, suspend, log out, reboot, shut down.
// Arrow keys or 1-5 pick, Enter runs, Escape or a click outside closes.
PanelWindow {
    id: menu

    readonly property bool shown: Panels.open === "power"
    property int selected: 0
    onShownChanged: if (shown) selected = 0

    readonly property var actions: [
        { icon: "󰌾", label: "Lock", cmd: ["lyric-shell", "lock"] },
        { icon: "󰒲", label: "Suspend", cmd: ["systemctl", "suspend"] },
        { icon: "󰍃", label: "Log out", cmd: ["uwsm", "stop"] },
        { icon: "󰜉", label: "Reboot", cmd: ["systemctl", "reboot"] },
        { icon: "󰐥", label: "Shut down", cmd: ["systemctl", "poweroff"] }
    ]
    function run(i) {
        Panels.close();
        Quickshell.execDetached(actions[i].cmd);
    }

    screen: Panels.screen ?? Quickshell.screens[0]
    visible: shown || backdrop.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusiveZone: -1
    WlrLayershell.namespace: "qs-lyric-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: Theme.alpha(Theme.background, 0.72)
        opacity: menu.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent; onClicked: Panels.close() }

        Item {
            anchors.fill: parent
            focus: menu.shown
            Keys.onPressed: event => {
                const n = menu.actions.length;
                if (event.key === Qt.Key_Escape) Panels.close();
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_H) menu.selected = (menu.selected + n - 1) % n;
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab) menu.selected = (menu.selected + 1) % n;
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) menu.run(menu.selected);
                else if (event.key >= Qt.Key_1 && event.key < Qt.Key_1 + n) menu.run(event.key - Qt.Key_1);
                else return;
                event.accepted = true;
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 22
            scale: menu.shown ? 1 : 0.97
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "SESSION"
                font { family: "Anurati"; pixelSize: 12; letterSpacing: 6 }
                color: Theme.alpha(Theme.foreground, 0.5)
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 14

                Repeater {
                    model: menu.actions
                    delegate: Rectangle {
                        id: button
                        required property var modelData
                        required property int index
                        readonly property bool lit: menu.selected === index
                        Layout.preferredWidth: 128
                        Layout.preferredHeight: 128
                        color: lit ? Theme.alpha(Theme.foreground, 0.07) : Theme.alpha(Theme.background, Theme.panelGlass)
                        border.width: 1
                        border.color: Theme.alpha(Theme.foreground, lit ? 0.9 : Theme.outline)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on border.color { ColorAnimation { duration: 120 } }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: menu.selected = button.index
                            onClicked: menu.run(button.index)
                        }
                        Text {
                            anchors { top: parent.top; right: parent.right; margins: 10 }
                            text: button.index + 1
                            font { family: Theme.font; pixelSize: 10 }
                            color: Theme.alpha(Theme.foreground, Theme.hint)
                        }
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 12
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: button.modelData.icon
                                font { family: Theme.font; pixelSize: 34 }
                                color: Theme.alpha(Theme.foreground, button.lit ? 1 : 0.55)
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: button.modelData.label.toLowerCase()
                                font { family: "Quicksand"; pixelSize: 14; weight: Font.Medium }
                                color: Theme.alpha(Theme.foreground, button.lit ? 1 : 0.7)
                            }
                        }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "← →  choose    enter  run    esc  close"
                font { family: Theme.font; pixelSize: 11 }
                color: Theme.alpha(Theme.foreground, Theme.hint)
            }
        }
    }
}
