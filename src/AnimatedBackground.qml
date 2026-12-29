// SPDX-License-Identifier: GPL-3.0-or-later
// Animated GIF / WebP wallpaper.

import QtQuick
import qs.config

AnimatedImage {
    property int pixelWidth
    property int pixelHeight
    property string path
    readonly property bool ready: status === Image.Ready || status === Image.Error

    anchors.fill: parent
    source: Config.fileUrl(path)
    fillMode: Config.options.background.fill === "fit" ? Image.PreserveAspectFit
            : Config.options.background.fill === "stretch" ? Image.Stretch
            : Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    playing: true
}
