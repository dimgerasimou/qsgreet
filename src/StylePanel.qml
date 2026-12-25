// SPDX-License-Identifier: GPL-3.0-or-later
// Everything on one panel on the left, in the theme's own colours. On the
// other monitors only a small one with the clock.

import QtQuick

Style {
    id: root

    Glass {
        id: panel
        backdrop: root.backdrop
        x: 32
        y: 32
        width: root.showForm ? 440 * root.unit : (clock.width + 96) * root.unit
        height: root.showForm ? parent.height - 64 : (clock.height + 64) * root.unit
        radius: 28
        strength: 0.84
    }

    Item {
        x: panel.x
        y: panel.y
        width: panel.width / root.unit
        height: panel.height / root.unit
        scale: root.unit
        transformOrigin: Item.TopLeft

        Clock {
            id: clock
            x: 40
            y: 28
            color: Config.colors.text
            align: Text.AlignLeft
            size: 124
        }

        LoginForm {
            id: login
            visible: root.showForm
            focus: true
            interactive: root.main
            area: root
            x: 40
            width: parent.width - 80
            anchors.verticalCenter: parent.verticalCenter
            align: Qt.AlignLeft
            beside: true
            avatarSize: 64
            fieldRadius: 28
        }

        InfoBar {
            visible: root.showForm
            anchors.left: parent.left
            anchors.leftMargin: 44
            y: Config.locker ? power.y + (power.height - height) / 2 : power.y - height - 24
        }

        SessionBox {
            id: session
            visible: root.showForm && !Config.locker
            anchors.left: parent.left
            anchors.leftMargin: 40
            anchors.verticalCenter: power.verticalCenter
            compact: true
            form: login
            area: root
        }

        PowerButtons {
            id: power
            visible: root.showForm && Config.showPower
            anchors.right: parent.right
            anchors.rightMargin: 40
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 36
            spacing: 8
            size: 40
        }
    }
}
