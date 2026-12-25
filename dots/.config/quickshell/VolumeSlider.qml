import QtQuick

// A LevelSlider for one PipeWire node (the speakers or the mic); `audio` is its PwNodeAudio
// and the icon button mutes it.
LevelSlider {
    id: volumeSlider

    property var audio
    property string unmutedIconName
    property string mutedIconName

    level: audio ? Math.min(1, audio.volume) : 0
    muted: audio ? audio.muted : false
    iconName: muted ? mutedIconName : unmutedIconName

    onLevelRequested: requestedLevel => {
        if (audio)
            audio.volume = requestedLevel;
    }
    onIconClicked: if (audio) audio.muted = !audio.muted
}
