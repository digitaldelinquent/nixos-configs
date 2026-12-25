import QtQuick
import QtQuick.Layouts

// A mute button, a draggable level and its percentage for one PipeWire node
// (the speakers or the mic); `audio` is that node's PwNodeAudio.
RowLayout {
    id: slider

    property var audio
    property string iconName
    property string mutedIconName

    readonly property real level: audio ? Math.min(1, audio.volume) : 0
    readonly property bool muted: audio ? audio.muted : false

    function setLevelFromX(x) {
        if (audio)
            audio.volume = Math.max(0, Math.min(1, x / track.width));
    }

    Layout.fillWidth: true
    spacing: 12

    Rectangle {
        implicitWidth: 32
        implicitHeight: 32
        radius: 16
        color: muteMouse.containsMouse ? Theme.surface0 : "transparent"

        Icon {
            anchors.centerIn: parent
            name: slider.muted ? slider.mutedIconName : slider.iconName
            color: slider.muted ? Theme.subtext : Theme.text
        }

        MouseArea {
            id: muteMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (slider.audio) slider.audio.muted = !slider.audio.muted
        }
    }

    Item {
        id: track
        Layout.fillWidth: true
        implicitHeight: 24

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Theme.surface1

            Rectangle {
                width: parent.width * slider.level
                height: parent.height
                radius: 3
                color: slider.muted ? Theme.subtext : Theme.accent
            }
        }

        Rectangle {
            x: track.width * slider.level - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: Theme.text
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => slider.setLevelFromX(mouse.x)
            onPositionChanged: mouse => slider.setLevelFromX(mouse.x)
            onWheel: wheel => {
                if (slider.audio)
                    slider.audio.volume = Math.max(0, Math.min(1, slider.level + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
            }
        }
    }

    Label {
        Layout.preferredWidth: 36
        horizontalAlignment: Text.AlignRight
        text: Math.round(slider.level * 100) + "%"
        color: slider.muted ? Theme.subtext : Theme.text
    }
}
