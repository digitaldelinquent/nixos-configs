import QtQuick
import QtQuick.Layouts

// The rounded card each bar popup (Wi-Fi, Bluetooth, power) is drawn in.
Rectangle {
    id: card

    default property alias content: column.data

    implicitWidth: 360
    implicitHeight: column.implicitHeight + 32
    radius: 16
    color: Theme.base
    border.color: Theme.surface0
    border.width: 1

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12
    }
}
