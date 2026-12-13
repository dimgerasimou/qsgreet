// SPDX-License-Identifier: GPL-3.0-or-later
// Still wallpaper. Decoded once, off the UI thread, at the monitor's real
// pixel size, then drawn by the GPU: no per-frame scaling.

import QtQuick

Image {
    property int pixelWidth
    property int pixelHeight
    property string path
    // loaded or failed (before loading starts the status is Null, which
    // must not count as ready)
    readonly property bool ready: status === Image.Ready || status === Image.Error

    anchors.fill: parent
    sourceSize.width: pixelWidth
    sourceSize.height: pixelHeight
    source: Config.fileUrl(path)
    // "wallpaperFill"
    fillMode: Config.wallpaperFill === "fit" ? Image.PreserveAspectFit
            : Config.wallpaperFill === "stretch" ? Image.Stretch
            : Image.PreserveAspectCrop
    asynchronous: true
    cache: false
}
