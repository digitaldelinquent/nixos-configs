import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// Everything audio, so no mixer app is needed: speaker and mic levels, a level per playing
// app, and which output and input device to use.
PopupCard {
    id: popup

    readonly property var outputDevices: Pipewire.nodes.values.filter(node => node.audio && node.isSink && !node.isStream)
    readonly property var inputDevices: Pipewire.nodes.values.filter(node => node.audio && !node.isSink && !node.isStream)
    readonly property var playingApps: Pipewire.nodes.values.filter(node => node.audio && node.type === PwNodeType.AudioOutStream)

    function deviceName(node) {
        return node.nickname || node.description || node.name;
    }

    function appName(node) {
        return node.properties["application.name"] || node.description || node.name;
    }

    // PipeWire only reports a node's volume and mute state while something tracks it.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].concat(popup.playingApps)
    }

    Label {
        text: "Sound"
        font.pixelSize: 15
        font.weight: Font.Bold
    }

    ColumnLayout {
        visible: Pipewire.defaultAudioSink !== null
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Output" }

        VolumeSlider {
            audio: Pipewire.defaultAudioSink?.audio ?? null
            unmutedIconName: "speaker"
            mutedIconName: "speakerMuted"
        }
    }

    ColumnLayout {
        visible: Pipewire.defaultAudioSource !== null
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Microphone" }

        VolumeSlider {
            audio: Pipewire.defaultAudioSource?.audio ?? null
            unmutedIconName: "mic"
            mutedIconName: "micMuted"
        }
    }

    ColumnLayout {
        visible: popup.playingApps.length > 0
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Apps" }

        Repeater {
            model: popup.playingApps

            ColumnLayout {
                id: appEntry
                required property var modelData
                Layout.fillWidth: true
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: 44
                    small: true
                    text: popup.appName(appEntry.modelData)
                }

                VolumeSlider {
                    audio: appEntry.modelData.audio
                    unmutedIconName: "speaker"
                    mutedIconName: "speakerMuted"
                }
            }
        }
    }

    DevicePicker {
        title: "Play on"
        devices: popup.outputDevices
        defaultDevice: Pipewire.defaultAudioSink
        iconName: "speaker"
        onPicked: device => Pipewire.preferredDefaultAudioSink = device
    }

    DevicePicker {
        title: "Record from"
        devices: popup.inputDevices
        defaultDevice: Pipewire.defaultAudioSource
        iconName: "mic"
        onPicked: device => Pipewire.preferredDefaultAudioSource = device
    }

    // Shown only when there is a choice to make.
    component DevicePicker: ColumnLayout {
        id: picker

        property string title
        property var devices
        property var defaultDevice
        property string iconName
        signal picked(var device)

        visible: devices.length > 1
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: picker.title }

        Repeater {
            model: picker.devices

            ListRow {
                required property var modelData
                readonly property bool isDefault: modelData === picker.defaultDevice
                highlighted: isDefault
                iconName: isDefault ? "check" : picker.iconName
                title: popup.deviceName(modelData)
                onClicked: picker.picked(modelData)
            }
        }
    }
}
