// SPDX-License-Identifier: GPL-3.0-or-later
// Blurs what is behind a see-through Rectangle: put it in one, with the colors
// of what is around it. Those for the wallpaper have the blurred picture of
// the window as "frost". Light parts turn darker under light text and dark
// ones lighter under dark text, only as far as reading it needs.

import QtQuick
import qs.config

ShaderEffect {
    id: root

    property var colors
    property bool wanted: true
    readonly property Item backdrop: colors.frost ?? null
    property real radius: parent.radius
    property color ink: colors.text
    property size area: Qt.size(width, height)
    property rect place: spot.place

    z: -1
    anchors.fill: parent
    visible: wanted && backdrop !== null && Config.options.form.blur > 0
    fragmentShader: Qt.resolvedUrl("shaders/frost.frag.qsb")

    Placement {
        id: spot
        item: root
        backdrop: root.backdrop
    }
}
