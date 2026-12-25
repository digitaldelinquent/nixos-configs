import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

// Bluetooth on/off, connected and paired devices, and a scan that lists new ones to pair.
PopupCard {
    id: popup

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var connectedDevices: devices.filter(device => device.connected)
    readonly property var pairedDevices: devices.filter(device => device.paired && !device.connected)
    readonly property var nearbyDevices: devices.filter(device => !device.paired)

    Component.onDestruction: if (adapter) adapter.discovering = false

    function iconFor(device) {
        if (device.icon.startsWith("input-keyboard"))
            return "keyboard";
        if (device.icon.startsWith("audio-head"))
            return "headphones";
        return "bluetooth";
    }

    function batteryText(device) {
        if (!device.batteryAvailable)
            return "";
        const percent = device.battery <= 1 ? device.battery * 100 : device.battery;
        return " · " + Math.round(percent) + "%";
    }

    RowLayout {
        Layout.fillWidth: true

        Label {
            Layout.fillWidth: true
            text: "Bluetooth"
            font.pixelSize: 15
            font.weight: Font.Bold
        }

        Switch {
            checked: popup.adapter?.enabled ?? false
            onClicked: if (popup.adapter) popup.adapter.enabled = !popup.adapter.enabled
        }
    }

    Label {
        visible: !(popup.adapter?.enabled ?? false)
        Layout.fillWidth: true
        Layout.topMargin: 12
        Layout.bottomMargin: 12
        horizontalAlignment: Text.AlignHCenter
        color: Theme.subtext
        text: "Bluetooth is off"
    }

    ColumnLayout {
        visible: (popup.adapter?.enabled ?? false) && popup.connectedDevices.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Connected" }

        Repeater {
            model: popup.connectedDevices

            ListRow {
                required property var modelData
                highlighted: true
                iconName: popup.iconFor(modelData)
                title: modelData.name || modelData.deviceName
                subtitle: "Connected" + popup.batteryText(modelData)
                actionText: "Disconnect"
                onActionClicked: modelData.disconnect()
            }
        }
    }

    ColumnLayout {
        visible: (popup.adapter?.enabled ?? false) && popup.pairedDevices.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Paired" }

        Repeater {
            model: popup.pairedDevices

            ListRow {
                required property var modelData
                iconName: popup.iconFor(modelData)
                title: modelData.name || modelData.deviceName
                subtitle: modelData.state === BluetoothDeviceState.Connecting ? "Connecting…" : "Not connected"
                actionText: "Connect"
                onActionClicked: modelData.connect()
            }
        }
    }

    ColumnLayout {
        visible: (popup.adapter?.discovering ?? false) && popup.nearbyDevices.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Nearby" }

        Repeater {
            model: popup.nearbyDevices.slice(0, 5)

            ListRow {
                required property var modelData
                iconName: popup.iconFor(modelData)
                title: modelData.name || modelData.deviceName || modelData.address
                subtitle: modelData.pairing ? "Pairing…" : ""
                actionText: modelData.pairing ? "" : "Pair"
                onActionClicked: modelData.pair()
            }
        }
    }

    OutlineButton {
        visible: popup.adapter?.enabled ?? false
        iconName: "refresh"
        text: popup.adapter?.discovering ? "Scanning… click to stop" : "Scan for devices"
        onClicked: popup.adapter.discovering = !popup.adapter.discovering
    }
}
