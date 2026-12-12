// SPDX-License-Identifier: GPL-3.0-or-later
// Still wallpaper. Decoded once, off the UI thread, at the monitor's real
// pixel size, then drawn by the GPU: no per-frame scaling.

import QtQuick
import QtQuick.Window

Image {
    // Ready or failed. Not "not loading": before the load starts the status
    // is Null, which made the panel fade in before its wallpaper.
    readonly property bool ready: status === Image.Ready || status === Image.Error

    anchors.fill: parent
    // wait until the window knows its screen, so the picture is decoded
    // once at the right size instead of twice
    source: Screen.width > 0 ? "file://" + Config.wallpaper : ""
    sourceSize.width: Screen.width * Screen.devicePixelRatio
    sourceSize.height: Screen.height * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
}
