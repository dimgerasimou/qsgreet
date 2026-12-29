// SPDX-License-Identifier: GPL-3.0-or-later
// Human users from /etc/passwd (scripts/users).
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    // [{ login, name, icon }]; icon is a file path or ""
    // The lock screen has only its own user, known before the script ends.
    property var list: Config.locker ? [{ login: me, name: me, icon: "" }] : []
    readonly property string me: Quickshell.env("USER") ?? ""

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
                const users = text.split("\n").filter(l => l.length > 0).map(l => {
                    const p = l.split("\t");
                    return { login: p[0], name: p[1] || p[0], icon: p[2] || "" };
                });
                const mine = users.filter(u => u.login === root.me);
                if (!Config.locker)
                    root.list = users;
                else if (mine.length > 0)
                    root.list = mine;
            }
        }
    }
}
