// SPDX-License-Identifier: GPL-3.0-or-later
// Still wallpaper. Decoded once, off the UI thread, at the monitor's real
// pixel size, then drawn by the GPU: no per-frame scaling.

import QtQuick
import qs.config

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
    fillMode: Config.options.background.fill === "fit" ? Image.PreserveAspectFit
            : Config.options.background.fill === "stretch" ? Image.Stretch
            : Image.PreserveAspectCrop
    asynchronous: true
    cache: false
}
