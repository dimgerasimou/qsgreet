// SPDX-License-Identifier: GPL-3.0-or-later
// Which monitor is the primary one.
pragma Singleton

import QtQuick
import Quickshell
import qs.config

Singleton {
    readonly property var main: {
        const screens = [];
        for (let i = 0; i < Quickshell.screens.length; i++)
            screens.push(Quickshell.screens[i]);
        if (screens.length === 0)
            return null;

        const name = Config.options.monitor;
        const named = screens.find(s => s.name.toLowerCase() === name.toLowerCase())
            ?? screens.find(s => Config.isModel(name, s));
        if (named)
            return named;

        // the biggest one (logical pixels); ties: first one
        return screens.reduce((best, s) => s.width * s.height > best.width * best.height ? s : best);
    }
}
