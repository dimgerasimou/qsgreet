// SPDX-License-Identifier: GPL-3.0-or-later
// Hours over minutes, beside the date and login.

import QtQuick
import QtQuick.Layouts

Style {
    id: root
    clockArea: Qt.rect(24, 24, 50, 52)

    Row {
        anchors.centerIn: parent
        spacing: 72
        scale: root.unit

        Clock {
            colors: root.wallColors
            anchors.verticalCenter: parent.verticalCenter
            stacked: true
            showDate: !root.showForm
            size: 260
            dateSize: 30
        }

        Column {
            visible: root.showForm
            anchors.verticalCenter: parent.verticalCenter
            width: 360
            spacing: 20

            Clock {
                colors: root.wallColors
                timeVisible: false
                align: Text.AlignLeft
                dateSize: 32
            }

            LoginForm {
                id: login
                focus: true
                interactive: root.main
                area: root
                width: parent.width
                colors: root.wallColors
                align: Qt.AlignLeft
                showAvatar: false
                fieldRadius: 28

                SessionBox {
                    compact: true
                    form: login
                    area: root
                    colors: root.wallColors
                }
            }
        }
    }

    InfoBar {
        visible: root.showForm
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 32
        scale: root.unit
        transformOrigin: Item.BottomLeft
        colors: root.wallColors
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
