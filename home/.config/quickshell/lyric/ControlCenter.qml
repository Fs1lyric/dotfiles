import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire

// Slide-out card on the right: quick toggles (Wi-Fi, Bluetooth, DND, stay awake,
// night light, mic), volume / mic / brightness, audio output, media and the
// notification history. Clicking outside or Escape closes it.
PanelWindow {
    id: cc

    readonly property bool shown: Panels.open === "control"
    // Which list is unfolded under the toggles: "wifi", "bluetooth", "output" or "".
    property string expanded: ""
    onShownChanged: if (!shown) { expanded = ""; pskTarget = null }

    screen: Panels.screen ?? Quickshell.screens[0]
    visible: shown || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "qs-lyric-control"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    MouseArea { anchors.fill: parent; onClicked: Panels.close() }

    // ---- data ---------------------------------------------------------------------

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    PwObjectTracker { objects: [cc.sink, cc.source, ...cc.outputs] }

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var wifiNetworks: !wifi ? [] : wifi.networks.values
        .filter(n => n.name !== "")
        .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
        .slice(0, 10)
    readonly property var wifiConnected: wifiNetworks.find(n => n.connected) ?? null
    // The secured network waiting for a password, if any.
    property var pskTarget: null
    Binding { target: cc.wifi; property: "scannerEnabled"; value: cc.shown && cc.expanded === "wifi"; when: cc.wifi !== null }

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var btDevices: !adapter ? [] : adapter.devices.values
        .filter(d => d.deviceName !== "" || d.paired)
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired))
    readonly property var btConnected: btDevices.filter(d => d.connected)
    Binding { target: cc.adapter; property: "discovering"; value: cc.shown && cc.expanded === "bluetooth"; when: cc.adapter !== null && cc.adapter.enabled }

    function wifiIcon(strength) { return strength > 0.75 ? "󰤨" : strength > 0.5 ? "󰤥" : strength > 0.25 ? "󰤢" : "󰤟" }
    function nodeName(n) { return n?.description || n?.nickname || n?.name || "" }
    function expand(name) { expanded = expanded === name ? "" : name; pskTarget = null }

    // ---- card ---------------------------------------------------------------------

    Rectangle {
        id: card
        anchors { top: parent.top; right: parent.right; topMargin: 10; rightMargin: cc.shown ? 12 : -20 }
        width: 420
        height: Math.min(content.implicitHeight + 36, cc.height - 20)
        opacity: cc.shown ? 1 : 0
        color: Theme.alpha(Theme.background, Theme.panelGlass)
        border.width: 1
        border.color: Theme.alpha(Theme.foreground, Theme.outline)
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on anchors.rightMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        // Swallow clicks so they don't reach the close-on-outside area.
        MouseArea { anchors.fill: parent }

        Item {
            anchors.fill: parent
            focus: cc.shown
            Keys.onEscapePressed: Panels.close()
        }

        Flickable {
            anchors { fill: parent; margins: 18 }
            contentHeight: content.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: content
                width: parent.width
                spacing: 14

                // -- header: time, date, power
                RowLayout {
                    Layout.fillWidth: true
                    SystemClock { id: clock; precision: SystemClock.Minutes }
                    // Mond face: the day in Anurati, time and date in Quicksand.
                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: Theme.mond(Qt.formatDateTime(clock.date, "dddd"))
                            font { family: "Anurati"; pixelSize: 11; letterSpacing: 4 }
                            color: Theme.alpha(Theme.foreground, 0.5)
                        }
                        Text {
                            text: Qt.formatDateTime(clock.date, "HH:mm")
                            font { family: "Quicksand"; pixelSize: 38; weight: Font.Light }
                            color: Theme.foreground
                        }
                        Text {
                            text: Qt.formatDateTime(clock.date, "d MMMM").toLowerCase()
                            font { family: "Quicksand"; pixelSize: 13 }
                            color: Theme.alpha(Theme.foreground, 0.55)
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredWidth: 36; Layout.preferredHeight: 36
                        color: Theme.alpha(Theme.foreground, power.containsMouse ? 0.07 : 0)
                        border.width: 1
                        border.color: Theme.alpha(Theme.foreground, power.containsMouse ? 0.9 : Theme.outline)
                        Text { anchors.centerIn: parent; text: "󰐥"; font { family: Theme.font; pixelSize: 16 } color: Theme.foreground }
                        MouseArea { id: power; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Panels.toggle("power") }
                    }
                }

                // -- toggles
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 6
                    columnSpacing: 6

                    Tile {
                        Layout.fillWidth: true
                        icon: !Networking.wifiEnabled ? "󰖪" : cc.wifiConnected ? cc.wifiIcon(cc.wifiConnected.signalStrength) : "󰤯"
                        label: "Wi-Fi"
                        detail: !Networking.wifiEnabled ? (cc.wired ? "Off · Ethernet" : "Off")
                              : cc.wifiConnected?.name ?? (cc.wired ? "Ethernet" : "Not connected")
                        active: Networking.wifiEnabled
                        expandable: cc.wifi !== null
                        expanded: cc.expanded === "wifi"
                        onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
                        onExpandToggled: cc.expand("wifi")
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: !cc.adapter?.enabled ? "󰂲" : cc.btConnected.length ? "󰂱" : "󰂯"
                        label: "Bluetooth"
                        detail: !cc.adapter ? "No adapter" : !cc.adapter.enabled ? "Off"
                              : cc.btConnected.length ? cc.btConnected.map(d => d.name).join(", ") : "On"
                        active: cc.adapter?.enabled ?? false
                        expandable: cc.adapter !== null
                        expanded: cc.expanded === "bluetooth"
                        onToggled: if (cc.adapter) cc.adapter.enabled = !cc.adapter.enabled
                        onExpandToggled: cc.expand("bluetooth")
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: Notifs.dnd ? "󰂛" : "󰂚"
                        label: "Do not disturb"
                        detail: Notifs.dnd ? "On" : "Off"
                        active: Notifs.dnd
                        onToggled: Notifs.dnd = !Notifs.dnd
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: "󰅶"
                        label: "Stay awake"
                        detail: SystemState.caffeine ? "Idle lock paused" : "Off"
                        active: SystemState.caffeine
                        onToggled: SystemState.toggleCaffeine()
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: "󰖔"
                        label: "Night light"
                        detail: SystemState.nightlight ? "Warm" : "Off"
                        active: SystemState.nightlight
                        onToggled: SystemState.toggleNightlight()
                    }
                    Tile {
                        Layout.fillWidth: true
                        readonly property bool muted: cc.source?.audio?.muted ?? true
                        icon: muted ? "󰍭" : "󰍬"
                        label: "Microphone"
                        detail: muted ? "Muted" : "Live"
                        active: !muted
                        onToggled: if (cc.source?.audio) cc.source.audio.muted = !cc.source.audio.muted
                    }
                }

                // -- Wi-Fi networks
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: cc.expanded === "wifi"
                    spacing: 2

                    Text {
                        visible: !Networking.wifiEnabled || cc.wifiNetworks.length === 0
                        leftPadding: 12
                        text: Networking.wifiEnabled ? "scanning" : "wi-fi is off"
                        font { family: Theme.font; pixelSize: 11 }
                        color: Theme.alpha(Theme.foreground, Theme.hint)
                    }
                    Repeater {
                        model: Networking.wifiEnabled ? cc.wifiNetworks : []
                        delegate: ColumnLayout {
                            id: net
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 4
                            ListRow {
                                Layout.fillWidth: true
                                icon: cc.wifiIcon(net.modelData.signalStrength)
                                label: net.modelData.name
                                active: net.modelData.connected
                                busy: net.modelData.stateChanging
                                detail: net.modelData.connected ? "Connected"
                                      : net.modelData.known ? "Saved"
                                      : net.modelData.security === WifiSecurityType.Open ? "Open" : "󰌾"
                                onClicked: {
                                    const n = net.modelData;
                                    if (n.connected) n.disconnect();
                                    else if (n.known || n.security === WifiSecurityType.Open) n.connect();
                                    else cc.pskTarget = cc.pskTarget === n ? null : n;
                                }
                            }
                            Rectangle {
                                visible: cc.pskTarget === net.modelData
                                Layout.fillWidth: true
                                implicitHeight: 36
                                color: "transparent"
                                border.width: 1
                                border.color: Theme.alpha(Theme.foreground, psk.activeFocus ? 0.85 : Theme.outline)
                                TextInput {
                                    id: psk
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    verticalAlignment: TextInput.AlignVCenter
                                    echoMode: TextInput.Password
                                    font { family: Theme.font; pixelSize: 13 }
                                    color: Theme.foreground
                                    selectionColor: Theme.alpha(Theme.foreground, 0.25)
                                    cursorDelegate: Rectangle { width: 1; color: Theme.foreground }
                                    onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                                    onAccepted: { net.modelData.connectWithPsk(text); cc.pskTarget = null }
                                    Keys.onEscapePressed: cc.pskTarget = null
                                    Text {
                                        visible: psk.text === ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "password, then enter"
                                        font { family: "Quicksand"; pixelSize: 13 }
                                        color: Theme.alpha(Theme.foreground, Theme.hint)
                                    }
                                }
                            }
                        }
                    }
                }

                // -- Bluetooth devices
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: cc.expanded === "bluetooth"
                    spacing: 2

                    Text {
                        visible: !cc.adapter?.enabled || cc.btDevices.length === 0
                        leftPadding: 12
                        text: cc.adapter?.enabled ? "looking for devices" : "bluetooth is off"
                        font { family: Theme.font; pixelSize: 11 }
                        color: Theme.alpha(Theme.foreground, Theme.hint)
                    }
                    Repeater {
                        model: cc.adapter?.enabled ? cc.btDevices : []
                        delegate: ListRow {
                            required property var modelData
                            Layout.fillWidth: true
                            icon: modelData.icon.includes("audio") || modelData.icon.includes("headset") ? "󰋋"
                                : modelData.icon.includes("input") ? "󰌌" : modelData.icon.includes("phone") ? "󰏲" : "󰂯"
                            label: modelData.name || modelData.address
                            active: modelData.connected
                            busy: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting
                                  || modelData.state === BluetoothDeviceState.Disconnecting
                            detail: modelData.connected ? (modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : "Connected")
                                  : modelData.paired ? "Paired" : "Pair"
                            onClicked: {
                                if (modelData.connected) modelData.disconnect();
                                else if (modelData.paired) modelData.connect();
                                else { modelData.trusted = true; modelData.pair(); }
                            }
                        }
                    }
                }

                // -- sliders
                Text {
                    Layout.topMargin: 6
                    text: "LEVELS"
                    font { family: "Anurati"; pixelSize: 10; letterSpacing: 4 }
                    color: Theme.alpha(Theme.foreground, 0.5)
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    SliderRow {
                        Layout.fillWidth: true
                        readonly property real vol: cc.sink?.audio?.volume ?? 0
                        readonly property bool muted: cc.sink?.audio?.muted ?? false
                        icon: muted ? "󰖁" : vol > 0.66 ? "󰕾" : vol > 0.33 ? "󰖀" : "󰕿"
                        value: vol
                        max: 2
                        dimmed: muted
                        onMoved: v => { if (cc.sink?.audio) { cc.sink.audio.muted = false; cc.sink.audio.volume = v } }
                        onIconClicked: if (cc.sink?.audio) cc.sink.audio.muted = !cc.sink.audio.muted
                    }
                    SliderRow {
                        Layout.fillWidth: true
                        readonly property bool muted: cc.source?.audio?.muted ?? true
                        icon: muted ? "󰍭" : "󰍬"
                        value: cc.source?.audio?.volume ?? 0
                        dimmed: muted
                        onMoved: v => { if (cc.source?.audio) cc.source.audio.volume = v }
                        onIconClicked: if (cc.source?.audio) cc.source.audio.muted = !cc.source.audio.muted
                    }
                    SliderRow {
                        Layout.fillWidth: true
                        icon: "󰃠"
                        value: SystemState.brightness / 100
                        onMoved: v => {
                            const p = Math.max(1, Math.round(v * 100));
                            if (p !== SystemState.brightness) SystemState.setBrightness(p);
                        }
                    }
                }

                // -- audio output picker
                ListRow {
                    Layout.fillWidth: true
                    icon: "󰓃"
                    label: cc.nodeName(cc.sink) || "No output"
                    detail: cc.expanded === "output" ? "󰅀" : "󰅂"
                    border.width: 1
                    border.color: Theme.alpha(Theme.foreground, cc.expanded === "output" ? 0.85 : Theme.outline)
                    onClicked: cc.expand("output")
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: cc.expanded === "output"
                    spacing: 2
                    Repeater {
                        model: cc.outputs
                        delegate: ListRow {
                            required property PwNode modelData
                            Layout.fillWidth: true
                            icon: modelData === cc.sink ? "󰄬" : ""
                            label: cc.nodeName(modelData)
                            active: modelData === cc.sink
                            onClicked: Pipewire.preferredDefaultAudioSink = modelData
                        }
                    }
                }

                // -- media
                Text {
                    Layout.topMargin: 6
                    visible: Media.player !== null
                    text: "PLAYING"
                    font { family: "Anurati"; pixelSize: 10; letterSpacing: 4 }
                    color: Theme.alpha(Theme.foreground, 0.5)
                }
                MediaCard {
                    Layout.fillWidth: true
                    visible: Media.player !== null
                }

                // -- notifications
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                    Text {
                        Layout.fillWidth: true
                        text: "NOTIFICATIONS"
                        font { family: "Anurati"; pixelSize: 10; letterSpacing: 4 }
                        color: Theme.alpha(Theme.foreground, 0.5)
                    }
                    Text {
                        visible: Notifs.count > 0
                        text: "clear all"
                        font { family: Theme.font; pixelSize: 11 }
                        color: Theme.alpha(Theme.foreground, clear.containsMouse ? 1 : Theme.hint)
                        MouseArea { id: clear; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clearAll() }
                    }
                }
                Text {
                    visible: Notifs.count === 0
                    Layout.fillWidth: true
                    Layout.bottomMargin: 6
                    horizontalAlignment: Text.AlignHCenter
                    text: "all caught up"
                    font { family: "Quicksand"; pixelSize: 13 }
                    color: Theme.alpha(Theme.foreground, Theme.hint)
                }
                Repeater {
                    model: Notifs.history.values.slice().reverse()
                    delegate: NotificationCard {
                        required property var modelData
                        Layout.fillWidth: true
                        notification: modelData
                        popup: false
                    }
                }
            }
        }
    }
}
