import QtQuick
import QtQuick.Shapes

// A stroke icon drawn from 24x24 SVG path data, so the bar needs no icon font.
Item {
    id: icon

    property string name
    property color color: Theme.text
    property real size: 18

    readonly property var pathByName: ({
        wifi: "M2 8.5a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M8.5 15.5a5 5 0 0 1 7 0M11 19a1 1 0 1 0 2 0a1 1 0 1 0 -2 0",
        bluetooth: "M7 7l10 10-5 5V2l5 5L7 17",
        power: "M12 2v10M18.4 6.6a9 9 0 1 1 -12.8 0",
        lock: "M6 11h12a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-12a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2zM8 11V7a4 4 0 0 1 8 0v4",
        moon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
        check: "M5 12l5 5L20 7",
        search: "M18 11a7 7 0 1 1 -14 0a7 7 0 1 1 14 0M21 21l-4.3 -4.3",
        refresh: "M21 12a9 9 0 1 1 -3 -6.7L21 8M21 3v5h-5",
        shield: "M12 3l8 3v6c0 5 -3.5 8 -8 9c-4.5 -1 -8 -4 -8 -9V6z",
        keyboard: "M4 6h16a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-16a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2zM7 14h10M6 10h.01M10 10h.01M14 10h.01M18 10h.01",
        play: "M7 4l13 8l-13 8z",
        pause: "M7 4h3v16h-3zM14 4h3v16h-3z",
        previous: "M19 20l-10 -8l10 -8zM5 19V5",
        next: "M5 4l10 8l-10 8zM19 5v14",
        chevronLeft: "M15 18l-6 -6l6 -6",
        chevronRight: "M9 18l6 -6l-6 -6",
        music: "M9 18V5l12 -2v13M9 18a3 3 0 1 1 -6 0a3 3 0 1 1 6 0M21 16a3 3 0 1 1 -6 0a3 3 0 1 1 6 0",
        sun:"M16 12a4 4 0 1 1 -8 0a4 4 0 1 1 8 0M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4 -1.4M17.7 6.3l1.4 -1.4",
        speaker:"M11 5L6 9H2v6h4l5 4V5zM15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14",
        speakerMuted: "M11 5L6 9H2v6h4l5 4V5zM22 9l-6 6M16 9l6 6",
        mic: "M12 2a3 3 0 0 1 3 3v6a3 3 0 0 1 -6 0V5a3 3 0 0 1 3 -3zM19 10v1a7 7 0 0 1 -14 0v-1M12 18v4",
        micMuted: "M12 2a3 3 0 0 1 3 3v6a3 3 0 0 1 -6 0V5a3 3 0 0 1 3 -3zM19 10v1a7 7 0 0 1 -14 0v-1M12 18v4M3 3l18 18",
        headphones:"M3 18v-6a9 9 0 0 1 18 0v6M21 19a2 2 0 0 1 -2 2h-1v-7h3zM3 19a2 2 0 0 0 2 2h1v-7H3z"
    })

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { xScale: icon.size / 24; yScale: icon.size / 24 }

        ShapePath {
            strokeColor: icon.color
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: icon.pathByName[icon.name] ?? "" }
        }
    }
}
