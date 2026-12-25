// SPDX-License-Identifier: GPL-3.0-or-later
// Reboot into the UEFI setup (on UEFI machines only), suspend, reboot and
// power off. In the preview the buttons only say what they would do.

import QtQuick
import Quickshell
import Quickshell.Io

Row {
    id: root

    spacing: 12

    property var colors: Config.colors
    property int size: 48
    // labels under the buttons, for a row at the top of the screen
    property bool tipBelow: false

    // booted with UEFI, so `systemctl reboot --firmware-setup` can work
    property bool efi: false

    function run(command) {
        if (Auth.available)
            Quickshell.execDetached(command);
        else
            Auth.message = "Preview: would run " + command.join(" ");
    }

    Process {
        running: true
        command: ["test", "-d", "/sys/firmware/efi"]
        onExited: code => root.efi = code === 0
    }

    IconButton {
        visible: root.efi
        icon: "󰘚"
        tip: "Reboot to UEFI"
        size: root.size
        tipBelow: root.tipBelow
        outlined: true
        colors: root.colors
        onClicked: root.run(["systemctl", "reboot", "--firmware-setup"])
    }
    IconButton {
        icon: "󰒲"
        tip: "Suspend"
        size: root.size
        tipBelow: root.tipBelow
        outlined: true
        colors: root.colors
        onClicked: root.run(["systemctl", "suspend"])
    }
    IconButton {
        icon: "󰜉"
        tip: "Reboot"
        size: root.size
        tipBelow: root.tipBelow
        outlined: true
        colors: root.colors
        onClicked: root.run(["systemctl", "reboot"])
    }
    IconButton {
        icon: "󰐥"
        tip: "Power off"
        size: root.size
        tipBelow: root.tipBelow
        outlined: true
        colors: root.colors
        danger: true
        onClicked: root.run(["systemctl", "poweroff"])
    }
}
