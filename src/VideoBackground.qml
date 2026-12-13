// SPDX-License-Identifier: GPL-3.0-or-later
// Looping, muted video wallpaper. Needs QtMultimedia with the FFmpeg
// backend (Arch: qt6-multimedia-ffmpeg). Every monitor decodes its own
// copy, so keep videos short and at screen resolution.

import QtQuick
import QtMultimedia

Video {
    property int pixelWidth
    property int pixelHeight
    readonly property bool ready: playbackState === MediaPlayer.PlayingState

    anchors.fill: parent
    source: Config.fileUrl(Config.wallpaper)
    fillMode: VideoOutput.PreserveAspectCrop
    autoPlay: true
    loops: MediaPlayer.Infinite
    muted: true
}
