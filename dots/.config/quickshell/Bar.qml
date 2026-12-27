import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

// A pill in a screen's top-right corner and the popup its icons open. Mod+i slides it in; it
// hides on Mod+i again, a click anywhere else, or (left collapsed) after 5 seconds.
// It shows the time and battery; clicking those adds the date and the popup icons.
PanelWindow {
    id: bar

    property bool revealed: false
    property bool expanded: false
    // "", "calendar", "wifi", "bluetooth", "volume", "brightness", "media" or "power"
    property string openPopup: ""

    readonly property var battery: UPower.displayDevice
    // Not until UPower is ready: at startup it briefly reports 0%, which would read as low.
    readonly property bool hasBattery: battery !== null && battery.ready && battery.isLaptopBattery
    readonly property int batteryPercent: hasBattery ? Math.round(battery.percentage <= 1 ? battery.percentage * 100 : battery.percentage) : 0
    readonly property bool charging: hasBattery && battery.state === UPowerDeviceState.Charging
    readonly property bool pluggedIn: hasBattery && !UPower.onBattery
    readonly property color batteryColor: charging ? Theme.green
        : batteryPercent < 20 ? Theme.red
        : batteryPercent < 40 ? Theme.yellow : Theme.green

    // Unplugged at 15%, then at 10% and 5%, the pill comes up pulsing red for 30 seconds. A
    // level is warned once, however the battery got there (waking from sleep at 8% warns for
    // the 10% level). UPower reports a 0% placeholder and unsettled values for a few seconds
    // after login, so warnings wait for them.
    readonly property int lowBatteryPercent: 15
    readonly property int lowBatteryStep: 5
    readonly property int lowBatteryWarningSeconds: 30
    property bool batterySettled: false
    readonly property bool batteryLow: batterySettled && hasBattery && UPower.onBattery && batteryPercent > 0 && batteryPercent <= lowBatteryPercent
    // The 15%, 10% or 5% level the battery has reached; a level reached again isn't warned again.
    readonly property int batteryLevel: lowBatteryPercent - lowBatteryStep * Math.floor((lowBatteryPercent - batteryPercent) / lowBatteryStep)
    property int lastWarnedLevel: lowBatteryPercent + 1
    property bool lowBatteryWarning: false
    readonly property bool pillShown: revealed || lowBatteryWarning

    onBatteryLevelChanged: checkLowBattery()
    onBatteryLowChanged: {
        if (!batteryLow) {
            lastWarnedLevel = lowBatteryPercent + 1;
            lowBatteryWarning = false;
            lowBatteryTimer.stop();
        }
        checkLowBattery();
    }

    function checkLowBattery() {
        if (!batteryLow || batteryLevel >= lastWarnedLevel)
            return;
        lastWarnedLevel = batteryLevel;
        lowBatteryWarning = true;
        lowBatteryTimer.restart();
    }

    Timer {
        interval: 10000
        running: true
        onTriggered: bar.batterySettled = true
    }

    Timer {
        id: lowBatteryTimer
        interval: bar.lowBatteryWarningSeconds * 1000
        onTriggered: bar.lowBatteryWarning = false
    }

    function togglePopup(name) {
        openPopup = openPopup === name ? "" : name;
    }

    function hide() {
        openPopup = "";
        revealed = false;
        expanded = false;
    }

    // Hidden, the window is a pixel that takes no input, so it never pulls the pointer off a
    // fullscreen game. Shown, it covers the whole screen so a click outside the pill can close it
    // (a layer surface never sees clicks outside itself). It overlaps windows rather than
    // reserving space either way.
    anchors.top: true
    anchors.right: true
    anchors.left: revealed
    anchors.bottom: revealed
    exclusionMode: ExclusionMode.Ignore
    // Overlay, not Top: niri draws fullscreen windows (games) above the Top layer.
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-bar"
    WlrLayershell.keyboardFocus: popupLoader.item?.wantsKeyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    color: "transparent"
    // Showing a low battery warning without being revealed, the window is just big enough for the
    // pill, so the rest of the screen still gets its clicks.
    implicitWidth: pillShown ? content.width : 1
    implicitHeight: pillShown ? content.height : 1
    mask: pillShown ? null : noInput

    Region { id: noInput }

    MouseArea {
        anchors.fill: parent
        enabled: bar.revealed
        onPressed: bar.hide()
    }

    // Mod+i opens the pill collapsed; pressed again or a click elsewhere closes it.
    Connections {
        target: BarShortcut

        function onToggleRequested() {
            if (bar.revealed)
                bar.hide();
            else
                bar.revealed = true;
        }
    }

    // Left collapsed, a glance at the time: it goes away 5 seconds after opening, or once the
    // mouse leaves it after that. Expanded or with a popup open, it stays.
    readonly property bool idleCollapsed: revealed && !expanded && openPopup === ""

    onRevealedChanged: if (revealed) collapsedGlanceTimer.restart()

    Timer {
        id: collapsedGlanceTimer
        interval: 5000
        onTriggered: if (bar.idleCollapsed && !contentHover.hovered) bar.hide()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Keeps the speakers' mute state current for the volume icon.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // Holds the pill and popup.
    Item {
        id: content
        visible: bar.pillShown
        anchors.top: parent.top
        anchors.right: parent.right
        width: Math.max(pill.implicitWidth, popupLoader.item?.implicitWidth ?? 0) + 16
        height: 8 + pill.implicitHeight + (popupLoader.item ? 8 + popupLoader.item.implicitHeight : 0) + 8

        // Clicks on the pill or popup (outside their buttons) shouldn't count as clicking away.
        MouseArea { anchors.fill: parent }

        HoverHandler {
            id: contentHover
            onHoveredChanged: if (!hovered && bar.idleCollapsed && !collapsedGlanceTimer.running) bar.hide()
        }

        Rectangle {
            id: pill
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: bar.pillShown ? 8 : -height - 8
            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            implicitWidth: pillRow.implicitWidth + 8
            implicitHeight: 32
            // Expanding grows the pill leftwards, uncovering the date and icons.
            width: implicitWidth
            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            radius: 16
            // 0.9 opacity, the same as the Zellij terminal window
            color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)
            border.color: bar.lowBatteryWarning ? Theme.red : Theme.surface0
            border.width: 1

            Rectangle {
                id: glowRing
                anchors.fill: parent
                anchors.margins: -4
                z: -1
                radius: parent.radius + 4
                color: "transparent"
                border.color: Theme.red
                border.width: 3
                visible: bar.lowBatteryWarning

                SequentialAnimation on opacity {
                    running: bar.lowBatteryWarning
                    loops: Animation.Infinite
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.15; duration: 700; easing.type: Easing.InOutSine }
                }
            }

            // Clips the row while the width animates; the glow ring sits outside the pill, so
            // the pill itself can't clip.
            Item {
                anchors.fill: parent
                clip: true

                RowLayout {
                    id: pillRow
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    // The date opens the calendar, highlighted like the icons while it's open.
                    Rectangle {
                        id: dateButton
                        readonly property bool active: bar.openPopup === "calendar"
                        visible: bar.expanded
                        Layout.leftMargin: 2
                        implicitWidth: dateLabel.implicitWidth + 20
                        implicitHeight: 26
                        radius: 13
                        color: active ? Theme.accent : dateMouse.containsMouse ? Theme.surface0 : "transparent"

                        Label {
                            id: dateLabel
                            anchors.centerIn: parent
                            text: Qt.formatDateTime(clock.date, "ddd, MMM d")
                            color: dateButton.active ? Theme.crust : Theme.text
                        }

                        MouseArea {
                            id: dateMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bar.togglePopup("calendar")
                        }
                    }

                    Divider { visible: bar.expanded }

                    BarButton {
                        visible: bar.expanded
                        iconName: "wifi"
                        active: bar.openPopup === "wifi"
                        onClicked: bar.togglePopup("wifi")
                    }

                    BarButton {
                        visible: bar.expanded && Bluetooth.defaultAdapter !== null
                        iconName: "bluetooth"
                        active: bar.openPopup === "bluetooth"
                        onClicked: bar.togglePopup("bluetooth")
                    }

                    BarButton {
                        visible: bar.expanded
                        iconName: Pipewire.defaultAudioSink?.audio?.muted ? "speakerMuted" : "speaker"
                        active: bar.openPopup === "volume"
                        onClicked: bar.togglePopup("volume")
                    }

                    BarButton {
                        visible: bar.expanded && Brightness.available
                        iconName: "sun"
                        active: bar.openPopup === "brightness"
                        onClicked: bar.togglePopup("brightness")
                    }

                    BarButton {
                        visible: bar.expanded && Media.activePlayer !== null
                        iconName: Media.activePlayer?.isPlaying ? "pause" : "music"
                        active: bar.openPopup === "media"
                        onClicked: bar.togglePopup("media")
                    }

                    BarButton {
                        visible: bar.expanded
                        iconName: "power"
                        active: bar.openPopup === "power"
                        onClicked: bar.togglePopup("power")
                    }

                    Divider { visible: bar.expanded }

                    // Time and battery; clicking them shows or hides the date and icons.
                    Rectangle {
                        implicitWidth: timeAndBattery.implicitWidth + 24
                        implicitHeight: 26
                        radius: 13
                        color: toggleMouse.containsMouse ? Theme.surface0 : "transparent"

                        Row {
                            id: timeAndBattery
                            anchors.centerIn: parent
                            spacing: 10

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Qt.formatDateTime(clock.date, "h:mm AP")
                                font.weight: Font.DemiBold
                            }

                            Row {
                                visible: bar.hasBattery
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 5

                                BatteryIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    percent: bar.batteryPercent
                                    pluggedIn: bar.pluggedIn
                                    fillColor: bar.batteryColor
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: bar.batteryPercent + "%"
                                    color: bar.batteryColor
                                }
                            }
                        }

                        MouseArea {
                            id: toggleMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                // Shown only for a low battery, the first click expands it instead of collapsing.
                                bar.expanded = bar.revealed ? !bar.expanded : true;
                                bar.revealed = true;
                                bar.openPopup = "";
                            }
                        }
                    }
                }
            }
        }

        Loader {
            id: popupLoader
            anchors.top: pill.bottom
            anchors.topMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            active: bar.openPopup !== ""
            sourceComponent: bar.openPopup === "calendar" ? calendarPopup
                : bar.openPopup === "wifi" ? wifiPopup
                : bar.openPopup === "bluetooth" ? bluetoothPopup
                : bar.openPopup === "volume" ? volumePopup
                : bar.openPopup === "brightness" ? brightnessPopup
                : bar.openPopup === "media" ? mediaPopup
                : bar.openPopup === "power" ? powerPopup : null

            // Each popup, including one switched to from another, fades in sliding down.
            onLoaded: popupIntro.restart()
            transform: Translate { id: popupShift }

            ParallelAnimation {
                id: popupIntro
                NumberAnimation { target: popupLoader; property: "opacity"; from: 0; to: 1; duration: 150; easing.type: Easing.OutCubic }
                NumberAnimation { target: popupShift; property: "y"; from: -8; to: 0; duration: 180; easing.type: Easing.OutCubic }
            }
        }
    }

    Component { id: calendarPopup; CalendarPopup {} }
    Component { id: wifiPopup; WifiPopup {} }
    Component { id: bluetoothPopup; BluetoothPopup {} }
    Component { id: volumePopup; VolumePopup {} }
    Component { id: brightnessPopup; BrightnessPopup {} }
    Component { id: mediaPopup; MediaCard { player: Media.activePlayer } }
    Component { id: powerPopup; PowerPopup {} }

    component Divider: Rectangle {
        Layout.leftMargin: 6
        Layout.rightMargin: 6
        implicitWidth: 1
        implicitHeight: 20
        color: Theme.surface1
    }

    component BarButton: Rectangle {
        id: barButton

        property string iconName
        property bool active: false
        signal clicked

        implicitWidth: 32
        implicitHeight: 26
        radius: 13
        color: active ? Theme.accent : buttonMouse.containsMouse ? Theme.surface0 : "transparent"

        Icon {
            anchors.centerIn: parent
            name: barButton.iconName
            size: 16
            color: barButton.active ? Theme.crust : Theme.text
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: barButton.clicked()
        }
    }

    component BatteryIcon: Item {
        id: batteryIcon

        property int percent
        property color fillColor
        property bool pluggedIn

        implicitWidth: 22
        implicitHeight: 12

        Rectangle {
            width: 19
            height: 12
            radius: 3
            color: "transparent"
            border.color: Theme.subtext
            border.width: 1.5

            Rectangle {
                x: 2.5
                y: 2.5
                width: Math.max(1, 14 * batteryIcon.percent / 100)
                height: 7
                radius: 1.5
                color: batteryIcon.fillColor
            }
        }

        Rectangle {
            x: 20
            y: 4
            width: 2
            height: 4
            radius: 1
            color: Theme.subtext
        }

        // A lightning bolt over the battery while plugged in; the dark outline keeps it
        // readable on both the fill and the empty part.
        Shape {
            visible: batteryIcon.pluggedIn
            x: 3.5
            y: 0
            width: 24
            height: 24
            preferredRendererType: Shape.CurveRenderer
            transform: Scale { xScale: 0.5; yScale: 0.5 }

            ShapePath {
                fillColor: Theme.text
                strokeColor: Theme.base
                strokeWidth: 2
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M13 2L3 14h9l-1 8 10-12h-9l1-8z" }
            }
        }
    }
}
