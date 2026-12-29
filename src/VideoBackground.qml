// SPDX-License-Identifier: GPL-3.0-or-later
// Looping, muted video wallpaper. Needs QtMultimedia with the FFmpeg
// backend (Arch: qt6-multimedia-ffmpeg). Every monitor decodes its own
// copy, so keep videos short and at screen resolution.

import QtQuick
import QtMultimedia
import qs.config

Video {
    property int pixelWidth
    property int pixelHeight
    property string path
    readonly property bool ready: playbackState === MediaPlayer.PlayingState

    anchors.fill: parent
    source: Config.fileUrl(path)
    fillMode: Config.options.background.fill === "fit" ? VideoOutput.PreserveAspectFit
            : Config.options.background.fill === "stretch" ? VideoOutput.Stretch
            : VideoOutput.PreserveAspectCrop
    autoPlay: true
    loops: MediaPlayer.Infinite
    muted: true
}
