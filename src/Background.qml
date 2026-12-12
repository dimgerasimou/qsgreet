// SPDX-License-Identifier: GPL-3.0-or-later
// The wallpaper: a still image, an animated GIF/WebP or a looping video,
// picked by the file extension. Each kind lives in its own file and is
// loaded only when used, so video support (QtMultimedia) is optional.

import QtQuick

Item {
    id: root

    // the monitor's size in real pixels, known from the start (not from
    // the window, which settles on its screen a moment later)
    required property int pixelWidth
    required property int pixelHeight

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
    }

    function load() {
        const file = ({
            video: "VideoBackground.qml",
            animated: "AnimatedBackground.qml",
            image: "ImageBackground.qml",
        })[kind];
        if (file)
            loader.setSource(file, { pixelWidth: pixelWidth, pixelHeight: pixelHeight });
        else
            loader.source = "";
    }

    onPathChanged: load()
    Component.onCompleted: load()
}
