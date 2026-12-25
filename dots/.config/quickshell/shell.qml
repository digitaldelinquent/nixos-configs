import Quickshell

// Quickshell entry point: the bar on every screen, the launcher, the volume/brightness OSD and notifications.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Launcher {}
    Osd {}
    Notifications {}
}
