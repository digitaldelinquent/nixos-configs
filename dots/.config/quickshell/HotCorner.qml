import QtQuick
import Quickshell
import Quickshell.Wayland

// The click target in a screen's top-right corner that opens the pill. It sits on the Top
// layer, which niri hides under fullscreen windows: over a game, a flick into the corner would
// take the pointer off the game. Mod+i still opens the pill there.
PanelWindow {
    signal clicked

    anchors.top: true
    anchors.right: true
    implicitWidth: 8
    implicitHeight: 8
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-hot-corner"
    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: parent.clicked()
    }
}
