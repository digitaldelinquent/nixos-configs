import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

// What's playing, shown in the notification stack when a media key is pressed: the album
// art, title and artist, and previous / play-pause / next buttons.
Rectangle {
    id: card

    property var player

    width: parent ? parent.width : 360
    implicitHeight: 84
    radius: 12
    // 0.9 opacity, the same as the pill and the Zellij terminal window
    color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)
    border.color: Theme.surface0
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        Rectangle {
            implicitWidth: 56
            implicitHeight: 56
            radius: 8
            color: Theme.surface0
            clip: true

            Image {
                id: albumArt
                anchors.fill: parent
                source: card.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Icon {
                visible: albumArt.status !== Image.Ready
                anchors.centerIn: parent
                name: "music"
                color: Theme.subtext
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                small: true
                text: card.player?.identity ?? ""
            }

            Label {
                Layout.fillWidth: true
                text: card.player?.trackTitle || "Nothing playing"
                font.weight: Font.DemiBold
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                color: Theme.subtext
                text: card.player?.trackArtist ?? ""
            }
        }

        MediaButton {
            iconName: "previous"
            enabled: card.player?.canGoPrevious ?? false
            onClicked: card.player.previous()
        }

        MediaButton {
            iconName: card.player?.isPlaying ? "pause" : "play"
            enabled: card.player?.canTogglePlaying ?? false
            onClicked: card.player.togglePlaying()
        }

        MediaButton {
            iconName: "next"
            enabled: card.player?.canGoNext ?? false
            onClicked: card.player.next()
        }
    }

    component MediaButton: Rectangle {
        id: mediaButton

        property string iconName
        signal clicked

        implicitWidth: 32
        implicitHeight: 32
        radius: 16
        opacity: enabled ? 1 : 0.4
        color: buttonMouse.containsMouse && enabled ? Theme.surface0 : "transparent"

        Icon {
            anchors.centerIn: parent
            name: mediaButton.iconName
            size: 16
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (mediaButton.enabled) mediaButton.clicked()
        }
    }
}
