import QtQuick
import QtQuick.Layouts

// One network or device row in a popup: a leading icon (or custom item), two lines of
// text and an optional action like "Connect" on the right.
Rectangle {
    id: row

    property string iconName
    property string title
    property string subtitle
    property string actionText
    property bool highlighted: false
    default property alias leading: leadingSlot.data

    signal clicked
    signal actionClicked

    Layout.fillWidth: true
    implicitHeight: 48
    radius: 10
    color: highlighted ? Theme.surface0 : rowMouse.containsMouse ? Qt.rgba(0.21, 0.23, 0.31, 0.5) : "transparent"

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        Item {
            id: leadingSlot
            implicitWidth: 18
            implicitHeight: 18

            Icon {
                visible: row.iconName !== ""
                name: row.iconName
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: row.title
                font.weight: Font.DemiBold
            }

            Label {
                Layout.fillWidth: true
                visible: row.subtitle !== ""
                small: true
                text: row.subtitle
            }
        }

        Label {
            visible: row.actionText !== ""
            text: row.actionText
            color: Theme.accent
            font.pixelSize: 12

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onClicked: row.actionClicked()
            }
        }
    }
}
