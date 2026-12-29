// SPDX-License-Identifier: GPL-3.0-or-later
// A user's picture in a circle. Without one (or when it fails to load):
// the first letter of their name on an accent circle
// or an outline person icon.

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.config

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
        visible: !root.hasIcon && Config.options.form.avatar !== "icon"

        // centred by its shape, not by the space the font leaves around it
        TextMetrics {
            id: shape
            font: initial.font
            text: initial.text
        }

        Text {
            id: initial
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: width / 2 - shape.tightBoundingRect.x - shape.tightBoundingRect.width / 2
            text: (root.user?.name ?? "?").charAt(0).toUpperCase()
            color: Config.colors.background
            font.family: Config.options.font
            font.pixelSize: Math.round(root.size * 0.45)
            font.weight: Font.Bold
        }
    }

    // Head and shoulders, drawn from the "user" icon of Tabler Icons (MIT).
    Shape {
        anchors.fill: parent
        visible: !root.hasIcon && Config.options.form.avatar === "icon"
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Config.colors.text
            strokeWidth: 2 * root.size / 24
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            scale: Qt.size(root.size / 24, root.size / 24)

            PathSvg { path: "M8 7a4 4 0 1 0 8 0a4 4 0 0 0 -8 0" }
            PathSvg { path: "M6 21v-2a4 4 0 0 1 4 -4h4a4 4 0 0 1 4 4v2" }
        }
    }

    // decoded at twice the size, so it stays sharp on scaled monitors
    Image {
        id: face
        anchors.fill: parent
        visible: false
        source: Config.fileUrl(root.user?.icon ?? "")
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
