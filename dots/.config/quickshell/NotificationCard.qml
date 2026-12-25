import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

// One notification: its icon, app, summary and body, a progress bar when the sender gives a
// "value" hint, and its action buttons. Clicking it runs the default action and dismisses it;
// it expires on its own unless it is critical or the mouse is over it.
Rectangle {
    id: card

    property var notification

    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property var progressValue: notification.hints["value"]
    readonly property var buttonActions: notification.actions.filter(action => action.identifier !== "default")
    readonly property string iconSource: notification.image !== ""
        ? notification.image
        : Quickshell.iconPath(notification.appIcon, true)

    function activate() {
        const defaultAction = notification.actions.find(action => action.identifier === "default");
        if (defaultAction)
            defaultAction.invoke();
        notification.dismiss();
    }

    width: parent ? parent.width : 360
    implicitHeight: content.implicitHeight + 28
    radius: 12
    // 0.9 opacity, the same as the pill and the Zellij terminal window
    color: Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.9)
    border.color: critical ? Theme.red : Theme.surface0
    border.width: 1

    Timer {
        id: expireTimer
        interval: card.notification.expireTimeout > 0 ? card.notification.expireTimeout : 5000
        running: !card.critical && !cardHover.hovered
        onTriggered: card.notification.expire()
    }

    // A replaced notification (same id, e.g. the next song) gets a fresh timeout.
    Connections {
        target: card.notification
        function onSummaryChanged() { expireTimer.restart(); }
        function onBodyChanged() { expireTimer.restart(); }
    }

    HoverHandler { id: cardHover }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.activate()
    }

    RowLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 12

        IconImage {
            visible: card.iconSource !== ""
            Layout.alignment: Qt.AlignTop
            implicitSize: 32
            source: card.iconSource
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Label {
                Layout.fillWidth: true
                small: true
                visible: text !== ""
                text: card.notification.appName
            }

            Label {
                Layout.fillWidth: true
                text: card.notification.summary
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.notification.body
                textFormat: Text.StyledText
                color: Theme.subtext
                wrapMode: Text.Wrap
                maximumLineCount: 4
            }

            Rectangle {
                visible: card.progressValue !== undefined
                Layout.fillWidth: true
                Layout.topMargin: 4
                implicitHeight: 6
                radius: 3
                color: Theme.surface1

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(100, Number(card.progressValue ?? 0))) / 100
                    height: parent.height
                    radius: 3
                    color: Theme.accent
                }
            }

            RowLayout {
                visible: card.buttonActions.length > 0
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8

                Repeater {
                    model: card.buttonActions

                    Rectangle {
                        id: actionButton
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: 8
                        color: actionMouse.containsMouse ? Theme.surface1 : Theme.surface0

                        Label {
                            anchors.centerIn: parent
                            width: parent.width - 16
                            horizontalAlignment: Text.AlignHCenter
                            text: actionButton.modelData.text
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                actionButton.modelData.invoke();
                                card.notification.dismiss();
                            }
                        }
                    }
                }
            }
        }
    }
}
