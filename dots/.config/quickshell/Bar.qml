import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

// A pill in a screen's top-right hot corner and the popup its icons open. Clicking the corner
// slides it in; it hides once the mouse leaves with no popup open, or on a click anywhere else.
// It shows the time and battery; clicking those adds the date and the popup icons.
PanelWindow {
    id: bar

    property bool revealed: false
    property bool expanded: false
    // "", "wifi", "bluetooth", "volume", "brightness", "media" or "power"
    property string openPopup: ""

    onOpenPopupChanged: if (openPopup === "" && !contentHover.hovered) hideTimer.restart()

    readonly property var battery: UPower.displayDevice
    // Not until UPower is ready: at startup it briefly reports 0%, which would read as low.
    readonly property bool hasBattery: battery !== null && battery.ready && battery.isLaptopBattery
    readonly property int batteryPercent: hasBattery ? Math.round(battery.percentage <= 1 ? battery.percentage * 100 : battery.percentage) : 0
    readonly property bool charging: hasBattery && battery.state === UPowerDeviceState.Charging
    readonly property color batteryColor: charging ? Theme.green
        : batteryPercent < 20 ? Theme.red
        : batteryPercent < 40 ? Theme.yellow : Theme.green

    // Low battery: only at or below 15% while unplugged does the pill flash in with a red
    // glow, then again every 5% lower. 0% is UPower's placeholder before it has real values.
    readonly property int lowBatteryPercent: 15
    readonly property bool batteryLow: hasBattery && UPower.onBattery && batteryPercent > 0 && batteryPercent <= lowBatteryPercent
    property int lastWarnedPercent: 101
    // UPower's values settle for a few seconds after login; warnings wait, then check once.
    property bool batterySettled: false

    onBatteryPercentChanged: checkLowBattery()
    onBatteryLowChanged: {
        if (!batteryLow)
            lastWarnedPercent = 101;
        checkLowBattery();
    }

    Timer {
        interval: 10000
        running: true
        onTriggered: {
            bar.batterySettled = true;
            bar.checkLowBattery();
        }
    }

    function checkLowBattery() {
        if (!batterySettled || !batteryLow)
            return;
        if (lastWarnedPercent > lowBatteryPercent || batteryPercent <= lastWarnedPercent - 5) {
            lastWarnedPercent = batteryPercent;
            warnLowBattery();
        }
    }

    function warnLowBattery() {
        revealed = true;
        lowBatteryGlow.restart();
        lowBatteryHideTimer.restart();
    }

    function togglePopup(name) {
        openPopup = openPopup === name ? "" : name;
    }

    // A low battery warning goes away by itself unless the mouse is on the pill.
    Timer {
        id: lowBatteryHideTimer
        interval: 5000
        onTriggered: if (!contentHover.hovered && bar.openPopup === "") bar.hide()
    }

    function hide() {
        hideTimer.stop();
        openPopup = "";
        revealed = false;
        expanded = false;
    }

    // Hidden, the window is just the click corner. Shown, it covers the whole screen so a
    // click outside the pill can close it (a layer surface never sees clicks outside itself).
    // It overlaps windows rather than reserving space either way.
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
    implicitWidth: hotCorner.width
    implicitHeight: hotCorner.height

    MouseArea {
        anchors.fill: parent
        enabled: bar.revealed
        onPressed: bar.hide()
    }

    Timer {
        id: hideTimer
        interval: 600
        onTriggered: {
            bar.revealed = false;
            bar.expanded = false;
        }
    }

    // Mod+i opens the pill already expanded and keeps it up until pressed again (or until
    // the mouse passes over it and leaves).
    Connections {
        target: BarShortcut

        function onToggleRequested() {
            hideTimer.stop();
            if (bar.revealed) {
                bar.hide();
            } else {
                bar.expanded = true;
                bar.revealed = true;
            }
        }
    }

    // A click in the very corner opens the pill. Click, not hover, so reaching for something
    // in a window's top-right corner doesn't pop it open by accident.
    Item {
        id: hotCorner
        anchors.top: parent.top
        anchors.right: parent.right
        width: 8
        height: 8
        z: 1

        MouseArea {
            anchors.fill: parent
            onPressed: {
                hideTimer.stop();
                bar.revealed = true;
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Keeps the speakers' mute state current for the volume icon.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // Holds the pill and popup, so hovering either one counts as staying on the bar.
    Item {
        id: content
        visible: bar.revealed
        anchors.top: parent.top
        anchors.right: parent.right
        width: Math.max(pill.implicitWidth, popupLoader.item?.implicitWidth ?? 0) + 16
        height: 8 + pill.implicitHeight + (popupLoader.item ? 8 + popupLoader.item.implicitHeight : 0) + 8

        // Clicks on the pill or popup (outside their buttons) shouldn't count as clicking away.
        MouseArea { anchors.fill: parent }

        HoverHandler {
            id: contentHover
            onHoveredChanged: {
                if (hovered)
                    hideTimer.stop();
                else if (bar.openPopup === "")
                    hideTimer.restart();
            }
        }

        Rectangle {
            id: pill
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: bar.revealed ? 8 : -height - 8
            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            implicitWidth: pillRow.implicitWidth + 8
            implicitHeight: 32
            radius: 16
            // 0.9 opacity, the same as the Zellij terminal window
            color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)
            border.color: bar.batteryLow ? Theme.red : Theme.surface0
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
                opacity: 0

                SequentialAnimation {
                    id: lowBatteryGlow
                    loops: 3
                    NumberAnimation { target: glowRing; property: "opacity"; to: 1; duration: 300 }
                    NumberAnimation { target: glowRing; property: "opacity"; to: 0; duration: 500 }
                }
            }

            RowLayout {
                id: pillRow
                anchors.centerIn: parent
                spacing: 0

                Label {
                    visible: bar.expanded
                    leftPadding: 12
                    rightPadding: 8
                    text: Qt.formatDateTime(clock.date, "ddd, MMM d")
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
                            bar.expanded = !bar.expanded;
                            bar.openPopup = "";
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
            sourceComponent: bar.openPopup === "wifi" ? wifiPopup
                : bar.openPopup === "bluetooth" ? bluetoothPopup
                : bar.openPopup === "volume" ? volumePopup
                : bar.openPopup === "brightness" ? brightnessPopup
                : bar.openPopup === "media" ? mediaPopup
                : bar.openPopup === "power" ? powerPopup : null
        }
    }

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
    }
}
