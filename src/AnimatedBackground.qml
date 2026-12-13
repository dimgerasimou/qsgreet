// SPDX-License-Identifier: GPL-3.0-or-later
// Animated GIF / WebP wallpaper.

import QtQuick

AnimatedImage {
    property int pixelWidth
    property int pixelHeight
    property string path
    readonly property bool ready: status === Image.Ready || status === Image.Error

    anchors.fill: parent
    source: Config.fileUrl(path)
    // "wallpaperFill"
    fillMode: Config.wallpaperFill === "fit" ? Image.PreserveAspectFit
            : Config.wallpaperFill === "stretch" ? Image.Stretch
            : Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    playing: true
}
