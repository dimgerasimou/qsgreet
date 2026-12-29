// SPDX-License-Identifier: GPL-3.0-or-later
// Shown when no wallpaper is set and "gradient" is on: a soft gradient made
// from the theme colors, so it follows any color scheme. Drawn by a small
// shader (shaders/gradient.frag) that dithers, so it doesn't band.

import QtQuick
import qs.config

ShaderEffect {
    id: root

    // same interface as the other backgrounds (unused here)
    property int pixelWidth
    property int pixelHeight
    property string path
    readonly property bool ready: true

    // shader inputs, matched by name (not "top"/"bottom": Item already has
    // those, as anchor lines)
    property color topColor: Config.colors.behind
    property color bottomColor: Config.colors.background
    property color glowColor: Config.colors.accent
    property real glowStrength: 0.22
    property size area: Qt.size(width, height)

    anchors.fill: parent
    fragmentShader: Qt.resolvedUrl("shaders/gradient.frag.qsb")
}
