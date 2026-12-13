// SPDX-License-Identifier: GPL-3.0-or-later
// Wayland sessions from /usr/share/wayland-sessions (scripts/sessions).
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // [{ name, exec, desktop }]
    property var list: []

    // QSGREET_DEMO=1 (make demo): made-up sessions instead of the
    // installed ones.
    readonly property bool demo: !!Quickshell.env("QSGREET_DEMO")

    Component.onCompleted: {
        if (demo)
            list = [
                { name: "Hyprland", exec: "start-hyprland", desktop: "hyprland" },
                { name: "niri", exec: "niri-session", desktop: "niri" },
                { name: "Sway", exec: "sway", desktop: "sway" },
            ];
    }

    Process {
        running: !root.demo
        command: ["sh", Quickshell.shellDir + "/scripts/sessions"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.list = text.split("\n").filter(l => l.length > 0).map(l => {
                    const p = l.split("\t");
                    return { name: p[0], exec: p[1], desktop: p[2] ?? "" };
                });
            }
        }
    }
}
