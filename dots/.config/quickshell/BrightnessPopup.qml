import QtQuick
import QtQuick.Layouts

// The screen brightness slider; it never goes below 1% so the screen can't go dark.
PopupCard {
    Label {
        text: "Brightness"
        font.pixelSize: 15
        font.weight: Font.Bold
    }

    LevelSlider {
        level: Brightness.level
        iconName: "sun"
        minimumLevel: 0.01
        onLevelRequested: requestedLevel => Brightness.set(requestedLevel)
    }
}
