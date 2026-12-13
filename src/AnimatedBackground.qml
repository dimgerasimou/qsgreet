// SPDX-License-Identifier: GPL-3.0-or-later
// Animated GIF / WebP wallpaper.

import QtQuick

AnimatedImage {
    property int pixelWidth
    property int pixelHeight
    readonly property bool ready: status === Image.Ready || status === Image.Error

    anchors.fill: parent
    source: Config.fileUrl(Config.wallpaper)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    playing: true
}
