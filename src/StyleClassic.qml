// SPDX-License-Identifier: GPL-3.0-or-later
// The clock over a card in the middle.

import QtQuick
import QtQuick.Layouts

Style {
    id: root

    Clock {
        frost: root.frost
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.16
        scale: root.unit
        transformOrigin: Item.Top
    }

    Glass {
        id: card
        visible: root.showForm
        backdrop: root.backdrop
        x: (parent.width - width) / 2 + login.shakeX * root.unit
        // a bit above the middle
        y: parent.height * 0.44
        width: 460 * root.unit
        height: (login.fullHeight + 72) * root.unit
        radius: Config.radius * root.unit
        border.width: 2
        border.color: Config.alpha(Config.colors.accent, 0.8)
    }

    LoginForm {
        id: login
        visible: root.showForm
        focus: true
        interactive: root.main
        area: root
        x: (parent.width - width) / 2
        y: card.y + 36 * root.unit
        width: 388
        scale: root.unit
        transformOrigin: Item.Top

        SessionBox {
            Layout.fillWidth: true
            form: login
            area: root
        }
    }

    InfoBar {
        visible: root.showForm
        anchors.left: parent.left
        anchors.leftMargin: 32
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 32
        scale: root.unit
        transformOrigin: Item.BottomLeft
        colors: root.wallColors
    }

    PowerButtons {
        id: power
        visible: root.showForm && Config.showPower
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 32
        scale: root.unit
        transformOrigin: Item.BottomRight
        colors: root.wallColors
    }
}
