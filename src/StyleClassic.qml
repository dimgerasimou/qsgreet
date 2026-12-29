// SPDX-License-Identifier: GPL-3.0-or-later
// The clock over a card in the middle.

import QtQuick
import QtQuick.Layouts
import qs.config

Style {
    id: root
    clockArea: Qt.rect(34, 14, 32, 30)

    Clock {
        colors: root.wallColors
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
        radius: Config.options.form.radius * root.unit
        border.width: 2
        border.color: Qt.alpha(Config.colors.accent, 0.8)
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
        visible: root.showForm
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 32
        scale: root.unit
        transformOrigin: Item.BottomRight
        colors: root.wallColors
    }
}
