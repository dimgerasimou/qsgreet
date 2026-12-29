// SPDX-License-Identifier: GPL-3.0-or-later
// Turns the monitors off after "screen_off" seconds without input, and
// back on at the first key or mouse move. The typed password is cleared
// too. Off in the preview, where it would blank your own session.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

IdleMonitor {
    enabled: Auth.available && Config.options.screen_off > 0
    timeout: Config.options.screen_off
    respectInhibitors: false

    onIsIdleChanged: {
        if (isIdle)
            Auth.input = "";
        Quickshell.execDetached(["hyprctl", "dispatch",
            `hl.dsp.dpms({ action = "${isIdle ? "off" : "on"}" })`]);
    }
}
