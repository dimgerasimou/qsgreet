// SPDX-License-Identifier: GPL-3.0-or-later
// The greeter's full-screen window on one monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win

    required property var modelData
    // the primary monitor takes the keyboard (and shows the form)
    readonly property bool main: modelData === Monitors.main

    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    // Black, like the compositor behind it (misc.background_color in
    // hyprland.lua): the greeter fades in from black and out to black, so
    // there is no flash of another colour on the way in or out.
    color: "black"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qsgreet"
    WlrLayershell.keyboardFocus: main ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Greeter {
        anchors.fill: parent
        monitor: win.modelData
        main: win.main
    }
}
