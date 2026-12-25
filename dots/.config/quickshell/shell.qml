import Quickshell

// Quickshell entry point: the bar on every screen, the Mod+Space launcher and the volume OSD.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Launcher {}
    VolumeOsd {}
}
