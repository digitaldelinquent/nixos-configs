pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The screen backlight through brightnessctl, for the bar's slider and the OSD. Screens
// without a backlight (the homelab's monitor) leave `available` false. niri's brightness
// keys run brightnessctl themselves, then `qs ipc call brightness changed` to show the OSD.
Singleton {
    id: brightness

    property bool available: false
    property real level: 0
    property bool announceNextRead: false
    property real levelToApply: 0

    signal changedByKeys

    // Moves the slider at once; brightnessctl runs at most every 50 ms while dragging.
    function set(requestedLevel) {
        level = requestedLevel;
        levelToApply = requestedLevel;
        if (!applyTimer.running)
            applyTimer.start();
    }

    Timer {
        id: applyTimer
        interval: 50
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(brightness.levelToApply * 100) + "%"])
    }

    // Prints "device,class,current,percent,max".
    Process {
        id: reader
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            id: readerOutput
            onStreamFinished: {
                const fields = readerOutput.text.trim().split(",");
                brightness.available = fields.length >= 5 && Number(fields[4]) > 0;
                if (!brightness.available)
                    return;
                brightness.level = Number(fields[2]) / Number(fields[4]);
                if (brightness.announceNextRead) {
                    brightness.announceNextRead = false;
                    brightness.changedByKeys();
                }
            }
        }
    }

    IpcHandler {
        target: "brightness"

        function changed(): void {
            brightness.announceNextRead = true;
            reader.running = true;
        }
    }
}
