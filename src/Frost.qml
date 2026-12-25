// SPDX-License-Identifier: GPL-3.0-or-later
// Blurs what is behind a see-through Rectangle: put it in one, with the
// blurred picture of the window ("frost" of a Style's wallColors). Light
// parts turn darker under light text and dark ones lighter under dark text,
// only as far as reading it needs.

import QtQuick

ShaderEffect {
    id: root

    property Item backdrop
    property real radius: parent.radius
    property color ink: Config.wallText
    property size area: Qt.size(width, height)
    property rect place: spot.place

    z: -1
    anchors.fill: parent
    visible: backdrop !== null && Config.blurMax > 0
    fragmentShader: Qt.resolvedUrl("shaders/frost.frag.qsb")

    Placement {
        id: spot
        item: root
        backdrop: root.backdrop
    }
}
