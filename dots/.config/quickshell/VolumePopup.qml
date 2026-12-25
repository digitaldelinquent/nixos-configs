import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

// Speaker and mic levels, the output device to play on, and a button for the wiremix mixer.
PopupCard {
    id: popup

    readonly property var outputDevices: Pipewire.nodes.values.filter(node => node.audio && node.isSink && !node.isStream)

    function deviceName(node) {
        return node.nickname || node.description || node.name;
    }

    // PipeWire only reports a node's volume and mute state while something tracks it.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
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
        visible: popup.outputDevices.length > 1
        Layout.fillWidth: true
        spacing: 6

        Label { section: true; text: "Play on" }

        Repeater {
            model: popup.outputDevices

            ListRow {
                required property var modelData
                readonly property bool isDefault: modelData === Pipewire.defaultAudioSink
                highlighted: isDefault
                iconName: isDefault ? "check" : "speaker"
                title: popup.deviceName(modelData)
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }
    }

    OutlineButton {
        text: "Mixer"
        onClicked: Quickshell.execDetached(["ghostty", "-e", "wiremix"])
    }
}
