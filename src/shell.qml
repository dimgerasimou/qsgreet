// SPDX-License-Identifier: GPL-3.0-or-later
// qsgreet: a greetd greeter built with Quickshell.
// One full-screen surface per monitor, each at its native resolution. The
// primary monitor (see "primary" in the config) takes the keyboard and the
// cursor; it shows the login form, or every monitor does with
// "layout": "mirror".

import QtQuick
import Quickshell

ShellRoot {
    id: root

    readonly property var mainScreen: {
        const screens = [];
        for (let i = 0; i < Quickshell.screens.length; i++)
            screens.push(Quickshell.screens[i]);
        if (screens.length === 0)
            return null;

        // "primary": an output name (DP-1) or part of the monitor's model
        const want = Config.primary.toLowerCase();
        if (want !== "") {
            const match = screens.find(s => s.name.toLowerCase() === want)
                       ?? screens.find(s => (s.model ?? "").toLowerCase().includes(want));
            if (match)
                return match;
        }

        // otherwise the biggest monitor (logical pixels); ties: first one
        return screens.reduce((best, s) => s.width * s.height > best.width * best.height ? s : best);
    }

    // Put the cursor on the primary monitor, also when it shows up late
    // (e.g. a monitor on a second GPU). Skipped in the preview so your own
    // session's cursor isn't moved around.
    onMainScreenChanged: {
        if (mainScreen && Auth.available)
            Quickshell.execDetached(["hyprctl", "dispatch",
                `hl.dsp.focus({ monitor = "${mainScreen.name}" })`]);
    }

    Variants {
        model: Quickshell.screens

        GreeterWindow {
            main: modelData === root.mainScreen
        }
    }
}
