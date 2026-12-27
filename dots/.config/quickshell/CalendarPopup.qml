import QtQuick
import QtQuick.Layouts

// A month calendar, opened from the date in the pill. Today is highlighted, the arrows change
// month and clicking the month name goes back to the current one.
PopupCard {
    id: popup

    implicitWidth: 320

    // The bar creates the popup on open, so "today" is fresh each time it is shown.
    readonly property var today: new Date()
    property int shownYear: today.getFullYear()
    property int shownMonth: today.getMonth()
    // Six Sunday-first weeks, starting on the Sunday on or before the 1st.
    readonly property var gridStart: new Date(shownYear, shownMonth, 1 - new Date(shownYear, shownMonth, 1).getDay())

    function showMonthsFromShown(monthOffset) {
        const firstOfMonth = new Date(shownYear, shownMonth + monthOffset, 1);
        shownYear = firstOfMonth.getFullYear();
        shownMonth = firstOfMonth.getMonth();
    }

    function showCurrentMonth() {
        shownYear = today.getFullYear();
        shownMonth = today.getMonth();
    }

    RowLayout {
        Layout.fillWidth: true

        NavButton {
            iconName: "chevronLeft"
            onClicked: popup.showMonthsFromShown(-1)
        }

        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(new Date(popup.shownYear, popup.shownMonth, 1), "MMMM yyyy")
            font.pixelSize: 15
            font.weight: Font.Bold

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: popup.showCurrentMonth()
            }
        }

        NavButton {
            iconName: "chevronRight"
            onClicked: popup.showMonthsFromShown(1)
        }
    }

    GridLayout {
        Layout.alignment: Qt.AlignHCenter
        columns: 7
        rowSpacing: 2
        columnSpacing: 2

        Repeater {
            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

            Label {
                required property string modelData
                Layout.preferredWidth: 38
                horizontalAlignment: Text.AlignHCenter
                small: true
                text: modelData
            }
        }

        Repeater {
            model: 42

            Rectangle {
                id: dayCell

                required property int index
                readonly property var day: new Date(popup.gridStart.getFullYear(), popup.gridStart.getMonth(), popup.gridStart.getDate() + index)
                readonly property bool isToday: day.toDateString() === popup.today.toDateString()
                readonly property bool inShownMonth: day.getMonth() === popup.shownMonth

                implicitWidth: 38
                implicitHeight: 32
                radius: 8
                color: isToday ? Theme.accent : "transparent"

                Label {
                    anchors.centerIn: parent
                    text: dayCell.day.getDate()
                    color: dayCell.isToday ? Theme.crust : dayCell.inShownMonth ? Theme.text : Theme.surface1
                    font.weight: dayCell.isToday ? Font.Bold : Font.Normal
                }
            }
        }
    }

    component NavButton: Rectangle {
        id: navButton

        property string iconName
        signal clicked

        implicitWidth: 32
        implicitHeight: 32
        radius: 16
        color: navMouse.containsMouse ? Theme.surface0 : "transparent"

        Icon {
            anchors.centerIn: parent
            name: navButton.iconName
            size: 16
        }

        MouseArea {
            id: navMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: navButton.clicked()
        }
    }
}
