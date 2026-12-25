import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

// A thin bar across the top of a screen and the popup its icons open. Collapsed its right
// end shows the time and battery; clicking the time adds the date and the popup icons.
PanelWindow {
    id: bar

    property bool expanded: false
    // "", "wifi", "bluetooth", "volume" or "power"
    property string openPopup: ""

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && battery.isLaptopBattery
    readonly property int batteryPercent: hasBattery ? Math.round(battery.percentage <= 1 ? battery.percentage * 100 : battery.percentage) : 0
    readonly property bool charging: hasBattery && battery.state === UPowerDeviceState.Charging
    readonly property color batteryColor: charging ? Theme.green
        : batteryPercent < 20 ? Theme.red
        : batteryPercent < 40 ? Theme.yellow : Theme.green

    function togglePopup(name) {
        openPopup = openPopup === name ? "" : name;
    }

    // Flush with the screen edges, and windows start right below it. Only the strip's height
    // is reserved, so an open popup still overlaps the window under it.
    anchors.top: true
    anchors.left: true
    anchors.right: true
    exclusiveZone: strip.implicitHeight
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-bar"
    WlrLayershell.keyboardFocus: popupLoader.item?.wantsKeyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    color: "transparent"
    implicitHeight: strip.implicitHeight + (popupLoader.item ? 8 + popupLoader.item.implicitHeight : 0)
    // Only the strip and the popup take clicks; the space beside the popup passes them through.
    mask: Region {
        item: strip
        Region { item: popupLoader }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Keeps the speakers' mute state current for the volume icon.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Rectangle {
        id: strip
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        implicitHeight: 32
        // 0.9 opacity, the same as the Zellij terminal window
        color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)

        RowLayout {
            id: stripRow
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 6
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
        anchors.top: strip.bottom
        anchors.topMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 8
        active: bar.openPopup !== ""
        sourceComponent: bar.openPopup === "wifi" ? wifiPopup
            : bar.openPopup === "bluetooth" ? bluetoothPopup
            : bar.openPopup === "volume" ? volumePopup
            : bar.openPopup === "power" ? powerPopup : null
    }

    Component { id: wifiPopup; WifiPopup {} }
    Component { id: bluetoothPopup; BluetoothPopup {} }
    Component { id: volumePopup; VolumePopup {} }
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
