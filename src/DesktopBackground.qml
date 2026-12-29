// SPDX-License-Identifier: GPL-3.0-or-later
// The desktop as it was before locking. It starts sharp, blurs as the lock
// screen appears ("reveal" 0 to 1) and clears up again when unlocking.

import QtQuick
import QtQuick.Effects
import qs.config

Item {
    id: root

    property int pixelWidth
    property int pixelHeight
    property string path
    property real reveal: 0
    property color ink: "white"      // the text on it
    readonly property bool ready: image.status !== Image.Null && image.status !== Image.Loading

    anchors.fill: parent

    Image {
        id: image
        anchors.fill: parent
        source: Config.fileUrl(root.path)
        // loaded before the first frame, so there is no flash of black
        asynchronous: false
        cache: false
        visible: root.reveal === 0
    }

    MultiEffect {
        anchors.fill: parent
        source: image
        visible: root.reveal > 0
        autoPaddingEnabled: false
        blurEnabled: true
        blur: root.reveal
        blurMax: 64
        blurMultiplier: 1

        layer.enabled: root.ink.hslLightness > 0.5
        layer.effect: ShaderEffect {
            property var source
            property real amount: root.reveal
            property color ink: root.ink
            fragmentShader: Qt.resolvedUrl("shaders/calm.frag.qsb")
        }
    }
}
