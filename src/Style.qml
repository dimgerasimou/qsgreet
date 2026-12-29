// SPDX-License-Identifier: GPL-3.0-or-later
// What every Style*.qml is: an item that fills one monitor and places the
// clock and the login form on it.

import QtQuick
import qs.config

FocusScope {
    // this monitor has the keyboard
    property bool main: false
    // show the login form here, not only the clock
    property bool showForm: false
    // the wallpaper, for blurring
    property Item backdrop
    // for what sits on the wallpaper, from Ink
    property var wallColors: Config.colors
    // where the clock is on the wallpaper, in percent: x, y, width, height
    property rect clockArea
    // sizes grow with the monitor, but slower than it does
    readonly property real unit: Config.options.scale * (0.3 + 0.62 * height / 1080)

    // so the keys reach the form inside
    focus: true
    anchors.fill: parent
}
