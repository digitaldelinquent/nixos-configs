pragma Singleton

import QtQuick
import Quickshell

// Catppuccin Macchiato, matching dunst, hyprlock and zellij; mauve is hyprlock's accent.
Singleton {
    readonly property color crust: "#181926"
    readonly property color mantle: "#1e2030"
    readonly property color base: "#24273a"
    readonly property color surface0: "#363a4f"
    readonly property color surface1: "#494d64"
    readonly property color subtext: "#a5adcb"
    readonly property color text: "#cad3f5"
    readonly property color accent: "#c6a0f6"
    readonly property color green: "#a6da95"
    readonly property color yellow: "#eed49f"
    readonly property color red: "#ed8796"

    readonly property string fontFamily: "JetBrains Mono"
    readonly property int fontSize: 13
    readonly property int smallFontSize: 11
}
