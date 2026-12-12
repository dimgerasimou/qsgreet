// SPDX-License-Identifier: GPL-3.0-or-later
// qsgreet: a greetd greeter built with Quickshell.
// One full-screen surface per monitor, each at its native resolution. The
// biggest monitor gets the login form and the keyboard; the others show the
// wallpaper and the clock.

import QtQuick
import Quickshell

ShellRoot {
    id: root

    // the monitor with the most (logical) pixels
    readonly property var mainScreen: {
        let best = null;
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (!best || s.width * s.height > best.width * best.height)
                best = s;
        }
        return best;
    }

    Variants {
        model: Quickshell.screens

        GreeterWindow {
            main: modelData === root.mainScreen
        }
    }
}
