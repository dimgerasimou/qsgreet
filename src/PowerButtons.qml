// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Quickshell

Row {
    spacing: 8

    IconButton {
        icon: "󰒲"   // suspend
        onClicked: Quickshell.execDetached(["systemctl", "suspend"])
    }
    IconButton {
        icon: "󰜉"   // reboot
        onClicked: Quickshell.execDetached(["systemctl", "reboot"])
    }
    IconButton {
        icon: "󰐥"   // power off
        onClicked: Quickshell.execDetached(["systemctl", "poweroff"])
    }
}
