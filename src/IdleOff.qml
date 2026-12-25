// SPDX-License-Identifier: GPL-3.0-or-later
// Turns the monitors off after "idleTimeout" seconds without input, and
// back on at the first key or mouse move. The typed password is cleared
// too. Off in the preview, where it would blank your own session.

import QtQuick
import Quickshell
import Quickshell.Wayland

IdleMonitor {
    enabled: Auth.available && Config.idleTimeout > 0
    timeout: Config.idleTimeout
    respectInhibitors: false

    onIsIdleChanged: {
        if (isIdle)
            Auth.input = "";
        Quickshell.execDetached(["hyprctl", "dispatch",
            `hl.dsp.dpms({ action = "${isIdle ? "off" : "on"}" })`]);
    }
}
