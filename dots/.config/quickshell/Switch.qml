import QtQuick

// An on/off switch; it only reports clicks, the owner flips whatever `checked` is bound to.
Rectangle {
    id: toggle

    property bool checked
    signal clicked

    implicitWidth: 44
    implicitHeight: 26
    radius: height / 2
    color: checked ? Theme.accent : Theme.surface1

    Rectangle {
        width: 20
        height: 20
        radius: 10
        y: 3
        x: toggle.checked ? 21 : 3
        color: Theme.crust
        Behavior on x { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.clicked()
    }
}
