// SPDX-License-Identifier: GPL-3.0-or-later
// A user's picture in a circle, or their initial on an accent circle when
// there is no picture (or it fails to load).

import QtQuick
import QtQuick.Effects

Item {
    id: root

    // { login, name, icon } from Users.list
    property var user: null
    property int size: 44

    width: size
    height: size

    readonly property bool hasIcon: face.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Config.colors.accent
        visible: !root.hasIcon

        Text {
            anchors.centerIn: parent
            text: (root.user?.name ?? "?").charAt(0).toUpperCase()
            color: Config.colors.surface
            font.family: Config.font
            font.pixelSize: Math.round(root.size * 0.45)
            font.weight: Font.Bold
        }
    }

    // decoded at twice the size, so it stays sharp on scaled monitors
    Image {
        id: face
        anchors.fill: parent
        visible: false
        source: root.user?.icon ? "file://" + root.user.icon : ""
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
    }

    Rectangle {
        id: circle
        anchors.fill: parent
        radius: width / 2
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: face
        visible: root.hasIcon
        maskEnabled: true
        maskSource: circle
        // soft edge instead of jagged pixels
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
}
