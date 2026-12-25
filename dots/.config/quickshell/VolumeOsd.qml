import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// The on-screen level shown for a moment whenever the speaker volume, speaker mute or mic
// mute changes, whether from the volume keys, a knob or another app.
Scope {
    id: osd

    readonly property var speakers: Pipewire.defaultAudioSink
    readonly property var microphone: Pipewire.defaultAudioSource
    // "speakers" or "microphone": which node changed last
    property string shownNode: "speakers"
    property bool showing: false
    // PipeWire reports a node's first volume and mute values as changes, at login and when
    // the default device switches; those aren't the user changing anything.
    property bool settled: false

    onSpeakersChanged: unsettle()
    onMicrophoneChanged: unsettle()
    Component.onCompleted: unsettle()

    function unsettle() {
        settled = false;
        settleTimer.restart();
    }

    function show(nodeName) {
        if (!settled)
            return;
        shownNode = nodeName;
        showing = true;
        hideTimer.restart();
    }

    PwObjectTracker {
        objects: [osd.speakers, osd.microphone]
    }

    Connections {
        target: osd.speakers?.audio ?? null
        function onVolumeChanged() { osd.show("speakers"); }
        function onMutedChanged() { osd.show("speakers"); }
    }

    Connections {
        target: osd.microphone?.audio ?? null
        function onMutedChanged() { osd.show("microphone"); }
    }

    Timer {
        id: settleTimer
        interval: 2000
        onTriggered: osd.settled = true
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.showing = false
    }

    LazyLoader {
        active: osd.showing

        PanelWindow {
            id: osdWindow

            readonly property bool showingMic: osd.shownNode === "microphone"
            readonly property var audio: showingMic ? osd.microphone?.audio : osd.speakers?.audio
            readonly property bool muted: audio?.muted ?? false
            readonly property real level: Math.min(1, audio?.volume ?? 0)

            anchors.bottom: true
            margins.bottom: 64
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell-osd"
            color: "transparent"
            implicitWidth: 280
            implicitHeight: 48
            // Clicks pass straight through to the window underneath.
            mask: Region {}

            Rectangle {
                anchors.fill: parent
                radius: 24
                color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)
                border.color: Theme.surface0
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    spacing: 14

                    Icon {
                        name: osdWindow.showingMic
                            ? (osdWindow.muted ? "micMuted" : "mic")
                            : (osdWindow.muted ? "speakerMuted" : "speaker")
                        color: osdWindow.muted ? Theme.subtext : Theme.text
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 6
                        radius: 3
                        color: Theme.surface1

                        Rectangle {
                            width: parent.width * (osdWindow.muted ? 0 : osdWindow.level)
                            height: parent.height
                            radius: 3
                            color: Theme.accent
                        }
                    }

                    Label {
                        Layout.preferredWidth: 44
                        horizontalAlignment: Text.AlignRight
                        text: osdWindow.muted ? "Muted" : Math.round(osdWindow.level * 100) + "%"
                        color: osdWindow.muted ? Theme.subtext : Theme.text
                    }
                }
            }
        }
    }
}
