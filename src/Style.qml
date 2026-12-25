// SPDX-License-Identifier: GPL-3.0-or-later
// What every Style*.qml is: an item that fills one monitor and places the
// clock and the login form on it.

import QtQuick

FocusScope {
    // this monitor has the keyboard
    property bool main: false
    // show the login form here, not only the clock
    property bool showForm: false
    // the wallpaper, for blurring
    property Item backdrop
    // the background, blurred, and the colours for what sits on it
    property Item frost
    readonly property var wallColors: Object.assign({}, Config.wallColors, { frost: frost })
    // sizes grow with the monitor, but slower than it does; "scale" is the
    // user's say in it
    readonly property real unit: Config.scale * (0.3 + 0.62 * height / 1080)

    // so the keys reach the form inside
    focus: true
    anchors.fill: parent
}
