// SPDX-License-Identifier: GPL-3.0-or-later
// qsgreet: a greetd greeter built with Quickshell.
// One full-screen surface per monitor, each at its native resolution. The
// primary monitor (see "monitor" in the settings) takes the keyboard and the
// cursor; it shows the login form, or every monitor does with
// "every_monitor". `qsgreet preview lock` shows the lock screen this way too.

import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root

    // Put the cursor on the primary monitor, also when it shows up late
    // (e.g. a monitor on a second GPU). Skipped in the preview so your own
    // session's cursor isn't moved around.
    readonly property var mainScreen: Monitors.main
    onMainScreenChanged: {
        if (mainScreen && Auth.available)
            Quickshell.execDetached(["hyprctl", "dispatch",
                `hl.dsp.focus({ monitor = "${mainScreen.name}" })`]);
    }

    // Hide the cursor while fading out after a successful login, so it isn't
    // left on the black screen until the compositor exits (and show it
    // again if the session then fails to start).
    Connections {
        target: Auth
        function onLeavingChanged() {
            if (Auth.available)
                Quickshell.execDetached(["hyprctl", "eval",
                    `hl.config({ cursor = { invisible = ${Auth.leaving} } })`]);
        }
    }

    IdleOff {}

    Variants {
        model: Shots.done ? Quickshell.screens : []

        GreeterWindow {}
    }
}
