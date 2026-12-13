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

    // QSGREET_DEMO=1 (make demo): made-up users instead of the real ones,
    // for screenshots of the preview
    readonly property bool demo: !!Quickshell.env("QSGREET_DEMO")

    Component.onCompleted: {
        if (demo)
            list = [
                { login: "alex", name: "Alex Doe", icon: "" },
                { login: "sam", name: "Sam Rivera", icon: "" },
                { login: "jordan", name: "Jordan Lee", icon: "" },
            ];
    }

    Process {
        running: !root.demo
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
