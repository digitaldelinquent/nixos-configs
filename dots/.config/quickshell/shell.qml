import Quickshell

// Quickshell entry point: the bar on every screen, the launcher, the volume/brightness OSD and notifications.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: screenScope
            required property var modelData

            Bar {
                id: bar
                screen: screenScope.modelData
            }

            HotCorner {
                screen: screenScope.modelData
                onClicked: bar.reveal()
            }
        }
    }

    Launcher {}
    Osd {}
    Notifications {}
}
