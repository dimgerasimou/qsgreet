// SPDX-License-Identifier: GPL-3.0-or-later
// A rounded, see-through surface over a blurred copy of the wallpaper.

import QtQuick
import QtQuick.Effects
import qs.config

Item {
    id: root

    // the wallpaper item; fills the window, like "area"
    required property Item backdrop
    // where this sits in the window (bindings on x/y alone would miss a
    // parent that moves)
    property real offsetX: x
    property real offsetY: y
    property real strength: 0.55
    property int radius: Config.options.form.radius
    property alias border: tint.border

    Item {
        id: blurArea
        anchors.fill: parent
        clip: true
        visible: false
        layer.enabled: true

        MultiEffect {
            source: root.backdrop
            x: -root.offsetX
            y: -root.offsetY
            width: root.backdrop.width
            height: root.backdrop.height
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1.0
            blurMax: Config.options.form.blur
        }
    }

    Rectangle {
        id: shape
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: blurArea
        maskEnabled: true
        maskSource: shape
    }

    Rectangle {
        id: tint
        anchors.fill: parent
        radius: root.radius
        color: Qt.alpha(Config.colors.background, root.strength)
    }
}
