// SPDX-License-Identifier: GPL-3.0-or-later
// A picture of each monitor from just before locking, to have the desktop
// behind the lock screen. Taken with grim, kept in memory ($XDG_RUNTIME_DIR)
// and deleted as soon as it is on screen.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    // the pictures are there, or there won't be any
    property bool done: false
    // { output name: path }; a monitor without one shows the wallpaper
    property var files: ({})

    readonly property string dir: Quickshell.env("XDG_RUNTIME_DIR") + "/qsgreet-shots"

    // first of all: once locked it can't be
    readonly property bool configured: Config.loaded
    onConfiguredChanged: if (configured) take()
    Component.onCompleted: if (configured) take()

    function take() {
        if (done || grim.running)
            return;
        // after a crash the session is locked: nothing to photograph
        if (!Config.locker || Config.options.background.show !== "desktop" || Quickshell.env("QSGREET_RELOCK")) {
            done = true;
            return;
        }
        grim.command = ["sh", Quickshell.shellDir + "/scripts/shots", dir]
            .concat(Quickshell.screens.map(s => s.name));
        grim.running = true;
    }

    Process {
        id: grim
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const name of text.split("\n").filter(n => n !== ""))
                    found[name] = root.dir + "/" + name + ".ppm";
                root.files = found;
                root.done = true;
            }
        }
    }

    // never keep the user waiting for the lock
    Timer {
        interval: 1000
        running: grim.running
        onTriggered: root.done = true
    }

    // every monitor has loaded its picture by then
    Timer {
        interval: 3000
        running: root.done
        onTriggered: Quickshell.execDetached(["rm", "-rf", root.dir])
    }
}
