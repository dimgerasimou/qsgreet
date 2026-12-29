// SPDX-License-Identifier: GPL-3.0-or-later
// The wallpaper: a still image, an animated GIF/WebP or a looping video,
// picked by the file extension, or the desktop as it was before locking, or a
// gradient, or nothing (the plain color under it). Each kind lives
// in its own file and is loaded only when used, so video support
// (QtMultimedia) is optional.

import QtQuick
import QtQuick.Effects
import qs.config

Item {
    id: root

    // the monitor's size in real pixels, known from the start (not from
    // the window, which settles on its screen a moment later)
    required property int pixelWidth
    required property int pixelHeight
    // the monitor (a Quickshell screen), to pick its own wallpaper
    required property var monitor

    // how far the greeter has faded in, which blurs the desktop, and the text on it
    property real reveal: 1
    property color ink: "white"

    // the desktop before locking (see Shots), or the wallpaper
    readonly property string shot: Shots.files[monitor?.name] ?? ""
    readonly property string path: shot || (["gradient", "color"].includes(Config.options.background.show) ? "" : Config.pictureFor(monitor))
    readonly property string kind: kindOf(path)
    // what to load; reloads whenever it changes
    readonly property string key: kindOf(path) + ":" + path

    // Worked out from the path directly, not read from `kind`, so load()
    // never sees a stale value. Nothing is picked for an empty path until
    // the config is read: the real wallpaper may still be on its way.
    function kindOf(p) {
        return p === "" ? (Config.loaded && Config.options.background.show !== "color" ? "gradient" : "none")
             : p === shot ? "desktop"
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

    // [background] blur: the loaded wallpaper blurred as a whole. It is made
    // a little bigger than the screen, so the blur's soft, darker edges
    // fall outside it.
    readonly property real blurAmount: ["gradient", "none", "desktop"].includes(kind) ? 0 : Config.options.background.blur

    Loader {
        id: loader
        anchors.fill: parent
        anchors.margins: root.blurAmount > 0 ? -64 * root.blurAmount : 0
        // drawn through the effect below instead, when blurred
        visible: root.blurAmount === 0
    }

    MultiEffect {
        anchors.fill: loader
        visible: root.blurAmount > 0
        source: loader
        autoPaddingEnabled: false
        blurEnabled: true
        blur: root.blurAmount
        blurMax: 64
    }

    function load() {
        const file = ({
            desktop: "DesktopBackground.qml",
            video: "VideoBackground.qml",
            animated: "AnimatedBackground.qml",
            image: "ImageBackground.qml",
            gradient: "GradientBackground.qml",
        })[kindOf(path)];
        if (file)
            loader.setSource(file, { pixelWidth: pixelWidth, pixelHeight: pixelHeight, path: path });
        else
            loader.source = "";
    }

    Binding {
        target: loader.item
        when: root.kind === "desktop" && loader.item !== null
        property: "reveal"
        value: root.reveal
    }
    Binding {
        target: loader.item
        when: root.kind === "desktop" && loader.item !== null
        property: "ink"
        value: root.ink
    }

    onKeyChanged: load()
    Component.onCompleted: load()
}
