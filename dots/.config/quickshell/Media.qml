pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The media player the pill and the media keys act on: whichever is playing, else the first.
Singleton {
    readonly property var activePlayer: Mpris.players.values.find(player => player.isPlaying) ?? Mpris.players.values[0] ?? null
}
