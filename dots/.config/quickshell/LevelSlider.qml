import QtQuick
import QtQuick.Layouts

// An icon button, a draggable 0-1 level and its percentage, for the volume and brightness
// popups. It only reports what the user asks for; the owner applies it and updates `level`.
RowLayout {
    id: slider

    property real level
    property bool muted: false
    property string iconName
    // The lowest level dragging or scrolling can reach (brightness keeps the screen lit).
    property real minimumLevel: 0

    signal levelRequested(real requestedLevel)
    signal iconClicked

    function request(requestedLevel) {
        levelRequested(Math.max(minimumLevel, Math.min(1, requestedLevel)));
    }

    Layout.fillWidth: true
    spacing: 12

    Rectangle {
        implicitWidth: 32
        implicitHeight: 32
        radius: 16
        color: iconMouse.containsMouse ? Theme.surface0 : "transparent"

        Icon {
            anchors.centerIn: parent
            name: slider.iconName
            color: slider.muted ? Theme.subtext : Theme.text
        }

        MouseArea {
            id: iconMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: slider.iconClicked()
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
            onPressed: mouse => slider.request(mouse.x / track.width)
            onPositionChanged: mouse => slider.request(mouse.x / track.width)
            onWheel: wheel => slider.request(slider.level + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }

    Label {
        Layout.preferredWidth: 36
        horizontalAlignment: Text.AlignRight
        text: Math.round(slider.level * 100) + "%"
        color: slider.muted ? Theme.subtext : Theme.text
    }
}
