// SPDX-License-Identifier: GPL-3.0-or-later
// The buttons to restart, suspend or turn off the computer. In the preview they
// only say what they would do.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Row {
    id: root

    spacing: 12
    height: size

    property var colors: Config.colors
    property int size: 48
    // labels under the buttons, for a row at the top of the screen
    property bool tipBelow: false

    // started with UEFI, so there are firmware settings to restart into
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

    readonly property var known: ({
        firmware: { icon: "󰘚", tip: "Reboot to UEFI", command: ["systemctl", "reboot", "--firmware-setup"] },
        suspend: { icon: "󰒲", tip: "Suspend", command: ["systemctl", "suspend"] },
        reboot: { icon: "󰜉", tip: "Reboot", command: ["systemctl", "reboot"] },
        shutdown: { icon: "󰐥", tip: "Power off", command: ["systemctl", "poweroff"] }
    })

    Repeater {
        model: Array.from(Config.options.buttons)
        IconButton {
            required property string modelData
            readonly property var button: root.known[modelData]
            visible: modelData !== "firmware" || root.efi
            icon: button.icon
            tip: button.tip
            size: root.size
            tipBelow: root.tipBelow
            outlined: true
            danger: modelData === "shutdown"
            colors: root.colors
            onClicked: root.run(button.command)
        }
    }
}
