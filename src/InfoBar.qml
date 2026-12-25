// SPDX-License-Identifier: GPL-3.0-or-later
// Bottom-left corner: the machine's name and, on laptops, the battery.

import QtQuick
import Quickshell
import Quickshell.Io

Row {
    id: root
    spacing: colors.chip === "transparent" ? 20 : 8

    property var colors: Config.colors
    property string hostname: ""
    property int battery: -1         // percent; -1 = no battery
    property bool charging: false

    // ---- hostname ----
    FileView {
        id: hostnameFile
        path: "/etc/hostname"
        printErrors: false
        // QSGREET_DEMO=1 (see Users.qml) shows a made-up name
        onLoaded: root.hostname = Users.demo ? "archlinux" : text().trim()
    }

    // ---- battery (sysfs has no change events, so poll) ----
    Process {
        id: batteryProc
        running: true
        command: ["sh", Quickshell.shellDir + "/scripts/battery"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split("\t");
                root.battery = p[0] !== "" ? parseInt(p[0]) : -1;
                root.charging = p[1] === "Charging" || p[1] === "Full";
            }
        }
    }

    Timer {
        interval: 30000
        repeat: true
        running: Config.showBattery
        onTriggered: batteryProc.running = true
    }

    readonly property var levels: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]

    component Entry: Rectangle {
        property string icon
        property string label
        property color tint: root.colors.subtext
        readonly property int padding: root.colors.chip === "transparent" ? 0 : 14

        implicitWidth: row.implicitWidth + 2 * padding
        implicitHeight: padding ? 40 : row.implicitHeight
        radius: height / 2
        color: root.colors.chip
        border.width: padding ? 1 : 0
        border.color: Config.alpha(root.colors.subtext, 0.25)

        Frost { backdrop: root.colors.frost ?? null }

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: icon
                color: tint
                font.family: Config.iconFont
                font.pixelSize: 20
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: label
                color: root.colors.subtext
                font.family: Config.font
                font.pixelSize: 16
            }
        }
    }

    Entry {
        visible: Config.showHostname && root.hostname !== ""
        icon: "󰌢"
        label: root.hostname
    }

    Entry {
        visible: Config.showBattery && root.battery >= 0
        icon: root.charging ? "󰂄"
            : root.levels[Math.max(0, Math.min(9, Math.ceil(root.battery / 10) - 1))]
        label: root.battery + "%"
        tint: root.battery <= 15 && !root.charging ? Config.colors.error : root.colors.subtext
    }
}
