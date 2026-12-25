import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking

// Wi-Fi on/off, nearby networks (a password field for new secured ones, Forget for saved
// ones) and VPN status.
PopupCard {
    id: popup

    readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property var networksByStrength: wifiDevice
        ? wifiDevice.networks.values.slice().sort((left, right) => right.signalStrength - left.signalStrength)
        : []
    readonly property var connectedNetworks: networksByStrength.filter(network => network.connected)
    readonly property var otherNetworks: networksByStrength.filter(network => !network.connected).slice(0, 6)
    property var networkNeedingPassword: null
    // The bar gives this popup keyboard focus only while the password field is showing.
    readonly property bool wantsKeyboard: networkNeedingPassword !== null

    // Scan only while the popup is open (the bar creates it on open and destroys it on close).
    Component.onCompleted: if (wifiDevice) wifiDevice.scannerEnabled = true
    Component.onDestruction: if (wifiDevice) wifiDevice.scannerEnabled = false

    function connectTo(network) {
        if (network.connected)
            return;
        if (network.known || network.security === WifiSecurityType.Open)
            network.connect();
        else
            networkNeedingPassword = network;
    }

    function signalBars(network) {
        return Math.max(1, Math.ceil(network.signalStrength * 4));
    }

    RowLayout {
        Layout.fillWidth: true

        Label {
            Layout.fillWidth: true
            text: "Wi-Fi"
            font.pixelSize: 15
            font.weight: Font.Bold
        }

        Switch {
            checked: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    Label {
        visible: !Networking.wifiEnabled || popup.wifiDevice === null
        Layout.fillWidth: true
        Layout.topMargin: 12
        Layout.bottomMargin: 12
        horizontalAlignment: Text.AlignHCenter
        color: Theme.subtext
        text: popup.wifiDevice === null ? "No Wi-Fi adapter" : "Wi-Fi is off"
    }

    ColumnLayout {
        visible: Networking.wifiEnabled && popup.connectedNetworks.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Connected" }

        Repeater {
            model: popup.connectedNetworks

            ListRow {
                id: connectedRow
                required property var modelData
                highlighted: true
                title: modelData.name
                subtitle: "Connected"
                actionText: "Disconnect"
                onActionClicked: modelData.disconnect()

                SignalBars { bars: popup.signalBars(connectedRow.modelData) }
            }
        }
    }

    ColumnLayout {
        visible: Networking.wifiEnabled && popup.otherNetworks.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Available" }

        Repeater {
            model: popup.otherNetworks

            ColumnLayout {
                id: networkEntry
                required property var modelData
                Layout.fillWidth: true
                spacing: 6

                ListRow {
                    title: networkEntry.modelData.name
                    subtitle: networkEntry.modelData.stateChanging ? "Connecting…"
                        : networkEntry.modelData.known ? "Saved" : ""
                    actionText: networkEntry.modelData.known ? "Forget" : ""
                    onClicked: popup.connectTo(networkEntry.modelData)
                    onActionClicked: networkEntry.modelData.forget()

                    SignalBars { bars: popup.signalBars(networkEntry.modelData) }
                }

                Rectangle {
                    visible: popup.networkNeedingPassword === networkEntry.modelData
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 10
                    color: Theme.mantle
                    border.color: Theme.accent
                    border.width: 1

                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        focus: visible
                        onVisibleChanged: if (visible) forceActiveFocus()
                        onAccepted: {
                            networkEntry.modelData.connectWithPsk(text);
                            text = "";
                            popup.networkNeedingPassword = null;
                        }
                        Keys.onEscapePressed: popup.networkNeedingPassword = null
                    }

                    Label {
                        visible: passwordInput.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        color: Theme.subtext
                        text: "Password, then Enter"
                    }
                }
            }
        }
    }

    ColumnLayout {
        visible: tailscaleStatus.text !== "" || mullvadStatus.state !== ""
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "VPN" }

        // Status only: turning Tailscale off from here would cut the homelab's SSH and DNS.
        ListRow {
            visible: tailscaleStatus.text !== ""
            iconName: "shield"
            title: "Tailscale"
            subtitle: tailscaleStatus.text
        }

        ListRow {
            visible: mullvadStatus.state !== ""
            iconName: "shield"
            title: "Mullvad"
            subtitle: mullvadStatus.state
            actionText: mullvadStatus.state === "Connected" ? "Disconnect" : "Connect"
            onActionClicked: {
                Quickshell.execDetached(["mullvad", mullvadStatus.state === "Connected" ? "disconnect" : "connect"]);
                mullvadRecheck.restart();
            }
        }
    }

    Process {
        id: tailscaleStatus
        property string text: ""
        running: true
        command: ["tailscale", "status", "--json"]
        stdout: StdioCollector {
            id: tailscaleOutput
            onStreamFinished: {
                try {
                    const status = JSON.parse(tailscaleOutput.text);
                    const address = status.Self?.TailscaleIPs?.[0] ?? "";
                    tailscaleStatus.text = status.BackendState === "Running" ? "Connected · " + address : status.BackendState;
                } catch (error) {
                    tailscaleStatus.text = "";
                }
            }
        }
    }

    Process {
        id: mullvadStatus
        // "Connected", "Disconnected", "Connecting"...; empty when mullvad isn't installed.
        property string state: ""
        running: true
        command: ["sh", "-c", "command -v mullvad >/dev/null && mullvad status | head -n1"]
        stdout: StdioCollector {
            id: mullvadOutput
            onStreamFinished: mullvadStatus.state = mullvadOutput.text.trim().split(" ")[0]
        }
    }

    Timer {
        id: mullvadRecheck
        interval: 1500
        onTriggered: mullvadStatus.running = true
    }

    component SignalBars: Row {
        id: signalRow
        property int bars: 4
        spacing: 1.3
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: 4

            Rectangle {
                required property int index
                width: 3
                height: 4 + index * 3
                radius: 1
                anchors.bottom: parent.bottom
                color: Theme.text
                opacity: index < signalRow.bars ? 1 : 0.3
            }
        }
    }
}
