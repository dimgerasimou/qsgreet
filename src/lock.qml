// SPDX-License-Identifier: GPL-3.0-or-later
// The lock screen (qsgreet --lock): the greeter's look on a session lock.
// The compositor shows nothing but these surfaces until "locked" is false,
// also if this program dies.

//@ pragma Env QSGREET_LOCK=1

import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root

    // the desktop is photographed first: once locked it can't be
    readonly property bool configured: Config.loaded
    onConfiguredChanged: if (configured) Shots.take()
    Component.onCompleted: if (configured) Shots.take()

    WlSessionLock {
        id: lock
        locked: Shots.done

        WlSessionLockSurface {
            id: surface
            color: "black"

            // the screen is only known a moment after the surface
            Loader {
                anchors.fill: parent
                focus: true
                active: surface.screen !== null
                sourceComponent: Greeter {
                    monitor: surface.screen
                    main: surface.screen === Monitors.main
                }
            }
        }
    }

    Connections {
        target: Auth
        function onUnlockedChanged() {
            lock.locked = false;
            Qt.quit();
        }
    }

    IdleOff {}
}
