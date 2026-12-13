// SPDX-License-Identifier: GPL-3.0-or-later
// Shown when no wallpaper is set and "gradient" is on: a soft gradient made
// from the theme colours, so it follows any colour scheme. Drawn by a small
// shader (shaders/gradient.frag) that dithers, so it doesn't band.

import QtQuick

ShaderEffect {
    id: root

    // same interface as the other backgrounds (unused here)
    property int pixelWidth
    property int pixelHeight
    readonly property bool ready: true

    // shader inputs, matched by name (not "top"/"bottom": Item already has
    // those, as anchor lines)
    property color topColor: Config.colors.background
    // only part of the way to surface, so the fade stays gentle
    property color bottomColor: Qt.tint(Config.colors.background, Config.alpha(Config.colors.surface, 0.6))
    property color glowColor: Config.colors.accent
    property real glowStrength: 0.12
    property size area: Qt.size(width, height)

    anchors.fill: parent
    fragmentShader: Qt.resolvedUrl("shaders/gradient.frag.qsb")
}
