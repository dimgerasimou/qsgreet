// SPDX-License-Identifier: GPL-3.0-or-later
// Human users from /etc/passwd (scripts/users).
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // [{ login, name, icon }]; icon is a file path or ""
    property var list: []

    Process {
        running: true
        command: ["sh", Quickshell.shellDir + "/scripts/users"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.list = text.split("\n").filter(l => l.length > 0).map(l => {
                    const p = l.split("\t");
                    return { login: p[0], name: p[1] || p[0], icon: p[2] || "" };
                });
            }
        }
    }
}
