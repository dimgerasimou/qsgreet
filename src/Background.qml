// SPDX-License-Identifier: GPL-3.0-or-later
// The wallpaper: a still image, an animated GIF or a looping video, picked
// by the file extension. Each kind lives in its own file and is loaded only
// when used, so video support (QtMultimedia) is an optional dependency.

import QtQuick

Item {
    id: root

    readonly property string path: Config.wallpaper
    readonly property string kind:
        path === "" ? "none"
      : /\.(mp4|webm|mkv|mov|m4v|avi)$/i.test(path) ? "video"
      : /\.(gif|webp)$/i.test(path) ? "animated"
      : "image"

    // true once there is something to show (or nothing will come)
    readonly property bool ready: kind === "none"
        || loader.status === Loader.Error
        || (loader.item?.ready ?? false)

    Loader {
        id: loader
        anchors.fill: parent
        source: ({
            video: "VideoBackground.qml",
            animated: "AnimatedBackground.qml",
            image: "ImageBackground.qml",
        })[root.kind] ?? ""
    }
}
