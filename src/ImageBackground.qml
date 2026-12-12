// SPDX-License-Identifier: GPL-3.0-or-later
// Still wallpaper. Decoded once, off the UI thread, at the monitor's real
// pixel size, then drawn by the GPU: no per-frame scaling.

import QtQuick
import QtQuick.Window

Image {
    readonly property bool ready: status !== Image.Loading

    anchors.fill: parent
    source: "file://" + Config.wallpaper
    sourceSize.width: Screen.width * Screen.devicePixelRatio
    sourceSize.height: Screen.height * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
}
