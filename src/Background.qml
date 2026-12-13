// SPDX-License-Identifier: GPL-3.0-or-later
// The wallpaper: a still image, an animated GIF/WebP or a looping video,
// picked by the file extension; with no wallpaper, the theme gradient (if
// "gradient" is on) or nothing (the window's plain colour). Each kind lives
// in its own file and is loaded only when used, so video support
// (QtMultimedia) is optional.

import QtQuick

Item {
    id: root

    // the monitor's size in real pixels, known from the start (not from
    // the window, which settles on its screen a moment later)
    required property int pixelWidth
    required property int pixelHeight

    readonly property string path: Config.wallpaper
    readonly property string kind: kindOf(path)
    // what to load; reloads whenever it changes
    readonly property string key: kindOf(path) + ":" + path

    // Worked out from the path directly, not read from `kind`, so load()
    // never sees a stale value. Nothing is picked for an empty path until
    // the config is read: the real wallpaper may still be on its way.
    function kindOf(p) {
        return p === "" ? (Config.loaded && Config.gradient ? "gradient" : "none")
             : /\.(mp4|webm|mkv|mov|m4v|avi)$/i.test(p) ? "video"
             : /\.(gif|webp)$/i.test(p) ? "animated"
             : "image";
    }

    // true once there is something to show (or nothing will come). An
    // empty path only counts once the config is read: before that it is
    // just the default, and the real wallpaper may still be on its way.
    readonly property bool ready: (kind === "none" && Config.loaded)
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
            gradient: "GradientBackground.qml",
        })[kindOf(path)];
        if (file)
            loader.setSource(file, { pixelWidth: pixelWidth, pixelHeight: pixelHeight });
        else
            loader.source = "";
    }

    onKeyChanged: load()
    Component.onCompleted: load()
}
