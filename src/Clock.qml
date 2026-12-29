// SPDX-License-Identifier: GPL-3.0-or-later
// The time and date, on the wallpaper or on a panel.

import QtQuick
import Quickshell
import qs.config

Column {
    id: root

    // of a Style: "colors" for the panel, "wallColors" for the wallpaper
    property var colors: Config.colors
    readonly property color color: colors.text
    property bool dateFirst: false
    property bool showDate: true
    property bool timeVisible: true
    // hours over minutes, whatever the format says about the order
    property bool stacked: false
    property int size: 112
    property int dateSize: 24
    property int align: Text.AlignHCenter

    // the blurred wallpaper behind it
    readonly property Item frost: colors.frost ?? null
    // dark text on a light wallpaper loses more to the glass
    readonly property bool lightText: color.hslLightness > 0.5
    readonly property bool glass: Config.options.clock.look === "glass" && frost !== null

    spacing: 4

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // a Text that turns to glass
    component ClockText: Text {
        id: line
        property real strength
        property real bevel: 0
        // drawn at twice the size it is shown at, for smooth edges
        readonly property real detail: 2 * root.scale * root.parent.scale * Screen.devicePixelRatio

        color: root.color
        font.family: Config.options.font

        layer.enabled: root.glass
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(width * detail), Math.ceil(height * detail))
        layer.effect: ShaderEffect {
            property var source
            property Item backdrop: root.frost
            property real strength: line.strength
            property real bevel: line.bevel
            property real shine: root.lightText ? 1 : 0.3
            property rect place: spot.place
            property color ink: root.color
            property size area: Qt.size(width, height)
            fragmentShader: Qt.resolvedUrl("shaders/glass.frag.qsb")
        }

        Placement {
            id: spot
            item: line
            backdrop: root.frost
        }
    }

    component DateText: ClockText {
        width: root.width
        horizontalAlignment: root.align
        text: Qt.formatDateTime(clock.date, Config.options.clock.date)
        strength: 0.9
        font.pixelSize: root.dateSize
        font.weight: Font.DemiBold
    }

    width: Math.max(timeVisible ? time.implicitWidth : 0, dateMetrics.width)

    TextMetrics {
        id: dateMetrics
        font.family: Config.options.font
        font.pixelSize: root.dateSize
        font.weight: Font.DemiBold
        text: root.showDate ? Qt.formatDateTime(clock.date, Config.options.clock.date) + " " : ""
    }

    DateText { visible: root.showDate && root.dateFirst }

    ClockText {
        id: time
        strength: root.lightText ? 0.5 : 0.75
        bevel: root.size * 0.014
        visible: root.timeVisible
        width: root.width
        horizontalAlignment: root.align
        text: root.stacked ? Qt.formatDateTime(clock.date, /ap?/i.test(Config.options.clock.time) ? "hh AP" : "HH").slice(0, 2)
                             + "\n" + Qt.formatDateTime(clock.date, "mm")
                           : Qt.formatDateTime(clock.date, Config.options.clock.time)
        lineHeight: root.stacked ? 0.78 : 1
        font.pixelSize: root.size
        font.weight: Font.Bold
    }

    DateText { visible: root.showDate && !root.dateFirst }
}
