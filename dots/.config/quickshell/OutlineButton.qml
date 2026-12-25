import QtQuick
import QtQuick.Layouts

// The full-width outlined button at the bottom of a popup ("Scan for devices", ...).
Rectangle {
    id: button

    property string text
    property string iconName
    signal clicked

    Layout.fillWidth: true
    implicitHeight: 44
    radius: 10
    color: buttonMouse.containsMouse ? Theme.surface0 : "transparent"
    border.color: Theme.surface1
    border.width: 1

    Row {
        anchors.centerIn: parent
        spacing: 8

        Icon {
            visible: button.iconName !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: button.iconName
            size: 16
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: button.text
        }
    }

    MouseArea {
        id: buttonMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
