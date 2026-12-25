// SPDX-License-Identifier: GPL-3.0-or-later
// A round button with a Nerd Font glyph. "outlined" gives it a ring and a
// faint fill (the power buttons), "danger" makes it turn the error colour
// (instead of the accent) on hover, and "tip" shows a label above it on hover.

import QtQuick

Rectangle {
    id: button

    property string icon: ""
    property int size: 44
    property bool outlined: false
    property bool danger: false
    property string tip: ""
    property bool tipBelow: false
    property var colors: Config.colors
    signal clicked()

    readonly property color tint: danger ? Config.colors.error : Config.colors.accent
    readonly property bool hovered: mouse.containsMouse

    width: size
    height: size
    radius: size / 2
    color: mouse.pressed ? Config.alpha(tint, 0.35)
         : hovered ? (danger ? Config.alpha(tint, 0.2) : Config.alpha(colors.hover, 0.8))
         : outlined ? colors.button
         : "transparent"
    border.width: outlined ? 2 : 0
    border.color: hovered ? tint : Config.alpha(colors.subtext, 0.35)

    Frost { backdrop: button.outlined ? button.colors.frost ?? null : null }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.hovered ? button.tint : button.colors.text
        font.family: Config.iconFont
        font.pixelSize: button.size * 0.45
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }

    // label above (or below) the button
    Rectangle {
        visible: button.tip !== ""
        opacity: button.hovered ? 1 : 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: button.tipBelow ? parent.height + 8 : -height - 8
        width: label.implicitWidth + 20
        height: label.implicitHeight + 10
        radius: height / 2
        color: Config.alpha(Config.colors.surface, 0.9)

        Behavior on opacity { NumberAnimation { duration: 120 } }

        Text {
            id: label
            anchors.centerIn: parent
            text: button.tip
            color: Config.colors.text
            font.family: Config.font
            font.pixelSize: 13
        }
    }

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }
}
