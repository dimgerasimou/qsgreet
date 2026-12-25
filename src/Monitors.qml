// SPDX-License-Identifier: GPL-3.0-or-later
// Which monitor is the primary one.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var main: {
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
}
