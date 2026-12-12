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

    Process {
        running: true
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
