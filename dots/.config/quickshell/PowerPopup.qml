import QtQuick
import QtQuick.Layouts
import Quickshell

// Lock, sleep and power off. Power off needs a second click within three seconds.
PopupCard {
    id: popup

    property bool powerOffArmed: false

    Label {
        text: "Power"
        font.pixelSize: 15
        font.weight: Font.Bold
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        PowerTile {
            iconName: "lock"
            title: "Lock"
            hint: "Mod+L"
            onClicked: Quickshell.execDetached(["loginctl", "lock-session"])
        }

        // hypridle's before_sleep_cmd locks the session first.
        PowerTile {
            iconName: "moon"
            title: "Sleep"
            hint: "Locks first"
            onClicked: Quickshell.execDetached(["systemctl", "suspend"])
        }

        PowerTile {
            iconName: "power"
            title: popup.powerOffArmed ? "Sure?" : "Power off"
            hint: popup.powerOffArmed ? "Click again" : "Shuts down"
            armed: popup.powerOffArmed
            onClicked: {
                if (popup.powerOffArmed) {
                    Quickshell.execDetached(["systemctl", "poweroff"]);
                } else {
                    popup.powerOffArmed = true;
                    disarmTimer.restart();
                }
            }
        }
    }

    Timer {
        id: disarmTimer
        interval: 3000
        onTriggered: popup.powerOffArmed = false
    }

    component PowerTile: Rectangle {
        id: tile

        property string iconName
        property string title
        property string hint
        property bool armed: false
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 96
        radius: 12
        color: armed ? Theme.red : tileMouse.containsMouse ? Theme.surface1 : Theme.surface0

        Column {
            anchors.centerIn: parent
            spacing: 8

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: tile.iconName
                size: 24
                color: tile.armed ? Theme.crust : Theme.text
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.title
                font.weight: Font.DemiBold
                color: tile.armed ? Theme.crust : Theme.text
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                small: true
                text: tile.hint
                color: tile.armed ? Theme.crust : Theme.subtext
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }
}
