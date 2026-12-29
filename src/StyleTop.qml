// SPDX-License-Identifier: GPL-3.0-or-later
// Date and clock at the top, login at the bottom.

import QtQuick

Style {
    id: root
    clockArea: Qt.rect(28, 6, 44, 26)

    Clock {
        colors: root.wallColors
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.07
        scale: root.unit
        transformOrigin: Item.Top
        dateFirst: true
        size: 170
        dateSize: 30
    }

    LoginForm {
        id: login
        visible: root.showForm
        focus: true
        interactive: root.main
        area: root
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.08
        width: 320
        scale: root.unit
        transformOrigin: Item.Bottom
        colors: root.wallColors
        avatarSize: 84
        fieldRadius: 28
    }

    Row {
        visible: root.showForm
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 32
        spacing: 8
        scale: root.unit
        transformOrigin: Item.BottomLeft
        z: login.sessionsOpen ? 1 : 0

        SessionBox {
            compact: true
            form: login
            area: root
            colors: root.wallColors
        }

        InfoBar { colors: root.wallColors }
    }

    PowerButtons {
        visible: root.showForm
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 32
        scale: root.unit
        transformOrigin: Item.BottomRight
        colors: root.wallColors
    }
}
