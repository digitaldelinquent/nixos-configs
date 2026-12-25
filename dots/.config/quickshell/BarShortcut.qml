pragma Singleton

import Quickshell
import Quickshell.Io

// niri's Mod+i runs `qs ipc call bar toggle`; every screen's bar listens for this signal.
Singleton {
    id: shortcut

    signal toggleRequested

    IpcHandler {
        target: "bar"

        function toggle(): void {
            shortcut.toggleRequested();
        }
    }
}
