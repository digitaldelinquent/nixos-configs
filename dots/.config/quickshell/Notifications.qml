import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Wayland

// The desktop's notification server (in place of dunst): the newest few notifications as
// cards in the top-right corner, just below where the pill opens. A now-playing card joins
// the top of the stack for a few seconds after a media key (`qs ipc call media changed`).
Scope {
    id: notifications

    readonly property int maximumShown: 5
    readonly property var newestFirst: server.trackedNotifications.values.slice().reverse().slice(0, maximumShown)
    // The player the media keys most likely control: whichever is playing, else the first.
    readonly property var mediaPlayer: Mpris.players.values.find(player => player.isPlaying) ?? Mpris.players.values[0] ?? null
    property bool showingMedia: false

    NotificationServer {
        id: server
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        onNotification: notification => notification.tracked = true
    }

    IpcHandler {
        target: "media"

        function changed(): void {
            notifications.showingMedia = true;
            mediaHideTimer.restart();
        }
    }

    Timer {
        id: mediaHideTimer
        interval: 3000
        running: notifications.showingMedia && !mediaHover.hovered
        onTriggered: notifications.showingMedia = false
    }

    PanelWindow {
        visible: notifications.newestFirst.length > 0 || (notifications.showingMedia && notifications.mediaPlayer !== null)
        anchors.top: true
        anchors.right: true
        margins.top: 48
        margins.right: 8
        exclusionMode: ExclusionMode.Ignore
        // Overlay so notifications show over fullscreen windows too.
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-notifications"
        color: "transparent"
        implicitWidth: 360
        implicitHeight: Math.max(1, cards.implicitHeight)
        mask: Region { item: cards }

        Column {
            id: cards
            width: parent.width
            spacing: 8

            MediaCard {
                visible: notifications.showingMedia && notifications.mediaPlayer !== null
                player: notifications.mediaPlayer

                HoverHandler { id: mediaHover }
            }

            Repeater {
                model: notifications.newestFirst

                NotificationCard {
                    required property var modelData
                    notification: modelData
                }
            }
        }
    }
}
