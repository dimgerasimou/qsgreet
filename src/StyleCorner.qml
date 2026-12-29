// SPDX-License-Identifier: GPL-3.0-or-later
// A big clock bottom left, login bottom right.

import QtQuick

Style {
    id: root
    clockArea: Qt.rect(3, 66, 38, 30)

    Clock {
        colors: root.wallColors
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 64 * root.unit
        anchors.bottomMargin: 28 * root.unit
        scale: root.unit
        transformOrigin: Item.BottomLeft
        align: Text.AlignLeft
        dateFirst: true
        size: 210
        dateSize: 32
        spacing: -16
    }

    LoginForm {
        id: login
        visible: root.showForm
        focus: true
        interactive: root.main
        area: root
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 64 * root.unit
        // room for the messages under it
        anchors.bottomMargin: 92 * root.unit
        width: 340
        scale: root.unit
        transformOrigin: Item.BottomRight
        colors: root.wallColors
        align: Qt.AlignRight
        beside: true
        avatarSize: 60
        fieldRadius: 28
    }

    Row {
        visible: root.showForm
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 32
        spacing: 8
        scale: root.unit
        transformOrigin: Item.TopLeft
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
        anchors.top: parent.top
        anchors.margins: 32
        scale: root.unit
        transformOrigin: Item.TopRight
        colors: root.wallColors
        tipBelow: true
    }
}
