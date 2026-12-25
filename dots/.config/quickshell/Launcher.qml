import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// The app launcher: every visible desktop entry, filtered as you type. niri's Mod+Space
// opens it with `qs ipc call launcher toggle`.
Scope {
    id: launcher

    property bool open: false

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcher.open = !launcher.open;
        }
    }

    // Created on open and destroyed on close, so every open starts with an empty search.
    LazyLoader {
        active: launcher.open

        PanelWindow {
            id: window

            property string query: ""
            property int selectedIndex: 0
            readonly property var apps: DesktopEntries.applications.values
                .filter(entry => !entry.noDisplay)
                .sort((left, right) => left.name.localeCompare(right.name))
            readonly property var matches: apps.filter(entry => {
                const needle = query.trim().toLowerCase();
                return needle === ""
                    || entry.name.toLowerCase().includes(needle)
                    || entry.genericName.toLowerCase().includes(needle)
                    || entry.keywords.some(keyword => keyword.toLowerCase().includes(needle));
            })

            function launch(entry) {
                if (!entry)
                    return;
                entry.execute();
                launcher.open = false;
            }

            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell-launcher"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            color: Qt.rgba(0.09, 0.1, 0.15, 0.55)

            MouseArea {
                anchors.fill: parent
                onClicked: launcher.open = false
            }

            Rectangle {
                x: (parent.width - width) / 2
                y: parent.height * 0.2
                width: 640
                height: cardColumn.implicitHeight
                radius: 16
                color: Theme.base
                border.color: Theme.surface0
                border.width: 1
                clip: true

                // Swallow clicks so only the dimmed area around the card closes the launcher.
                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    id: cardColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        spacing: 12

                        Icon {
                            name: "search"
                            color: Theme.accent
                        }

                        TextInput {
                            id: searchInput
                            Layout.fillWidth: true
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                            focus: true
                            text: window.query
                            onTextChanged: {
                                window.query = text;
                                window.selectedIndex = 0;
                            }
                            Component.onCompleted: forceActiveFocus()

                            Keys.onEscapePressed: launcher.open = false
                            Keys.onReturnPressed: window.launch(window.matches[window.selectedIndex])
                            Keys.onEnterPressed: window.launch(window.matches[window.selectedIndex])
                            Keys.onUpPressed: window.selectedIndex = Math.max(0, window.selectedIndex - 1)
                            Keys.onDownPressed: window.selectedIndex = Math.min(window.matches.length - 1, window.selectedIndex + 1)

                            Label {
                                visible: searchInput.text === ""
                                anchors.verticalCenter: parent.verticalCenter
                                color: Theme.subtext
                                font.pixelSize: 15
                                text: "Search apps"
                            }
                        }

                        Label {
                            small: true
                            text: window.matches.length + (window.matches.length === 1 ? " app" : " apps")
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Theme.surface0
                    }

                    ListView {
                        id: results
                        Layout.fillWidth: true
                        Layout.preferredHeight: 320
                        Layout.margins: 8
                        clip: true
                        spacing: 2
                        model: window.matches
                        currentIndex: window.selectedIndex
                        highlightFollowsCurrentItem: true

                        delegate: Rectangle {
                            id: resultRow

                            required property var modelData
                            required property int index
                            readonly property bool selected: index === window.selectedIndex

                            width: results.width
                            height: 48
                            radius: 10
                            color: selected ? Theme.surface0 : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 12

                                Item {
                                    implicitWidth: 28
                                    implicitHeight: 28

                                    IconImage {
                                        id: appIcon
                                        anchors.fill: parent
                                        source: Quickshell.iconPath(resultRow.modelData.icon, true)
                                        visible: source != ""
                                    }

                                    // Apps without a themed icon get their initial on a tile.
                                    Rectangle {
                                        anchors.fill: parent
                                        visible: !appIcon.visible
                                        radius: 8
                                        color: Theme.accent

                                        Label {
                                            anchors.centerIn: parent
                                            text: resultRow.modelData.name.charAt(0).toUpperCase()
                                            color: Theme.crust
                                            font.weight: Font.Bold
                                        }
                                    }
                                }

                                Label {
                                    text: resultRow.modelData.name
                                    font.weight: Font.DemiBold
                                }

                                Label {
                                    Layout.fillWidth: true
                                    small: true
                                    text: resultRow.modelData.genericName || resultRow.modelData.comment
                                }

                                Label {
                                    visible: resultRow.selected
                                    text: "↵"
                                    color: Theme.accent
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: window.selectedIndex = resultRow.index
                                onClicked: window.launch(resultRow.modelData)
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Theme.surface0
                    }

                    Row {
                        Layout.preferredHeight: 36
                        Layout.leftMargin: 16
                        spacing: 20

                        Label { anchors.verticalCenter: parent.verticalCenter; small: true; text: "↑↓ move" }
                        Label { anchors.verticalCenter: parent.verticalCenter; small: true; text: "↵ open" }
                        Label { anchors.verticalCenter: parent.verticalCenter; small: true; text: "esc close" }
                    }
                }
            }
        }
    }
}
