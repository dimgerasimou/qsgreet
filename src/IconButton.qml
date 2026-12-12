// SPDX-License-Identifier: GPL-3.0-or-later
// A round button with a Nerd Font glyph.

import QtQuick

Rectangle {
    id: button

    property string icon: ""
    property int size: 44
    signal clicked()

    width: size
    height: size
    radius: size / 2
    color: mouse.pressed ? Config.alpha(Config.colors.accent, 0.35)
         : mouse.containsMouse ? Config.alpha(Config.colors.hover, 0.8)
         : "transparent"

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: mouse.containsMouse ? Config.colors.accent : Config.colors.text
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

    Behavior on color { ColorAnimation { duration: 120 } }
}
