// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Quickshell

Column {
    spacing: 4

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, Config.timeFormat)
        color: Config.colors.text
        font.family: Config.font
        font.pixelSize: 112
        font.weight: Font.Bold
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, Config.dateFormat)
        color: Config.colors.subtext
        font.family: Config.font
        font.pixelSize: 24
    }
}
