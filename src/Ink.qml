// SPDX-License-Identifier: GPL-3.0-or-later
// The colors of what sits on the background of one monitor: light or dark
// text, whichever is easier to read where the clock is, and how much the
// background has to be dimmed for it.

import QtQuick
import qs.config
import "ink.js" as Contrast

Item {
    id: root

    required property Background background
    // where the clock is, in percent of the screen; empty if on a panel
    property rect area

    readonly property bool ready: !measures || measured !== null
    readonly property color text: isLight ? light : dark
    readonly property color tint: isLight ? "#000000" : light
    readonly property real dim: options.dim >= 0 ? options.dim
        : !hasPicture || area.width === 0 ? 0
        : !measures ? 0.5
        : measured?.[isLight ? "light" : "dark"] ?? 0.5

    readonly property var colors: {
        // with blur, Frost makes what is behind fit the text
        const box = Config.options.form.blur > 0 ? (isLight ? "#0dffffff" : "#40ffffff")
                                                 : (isLight ? "#8c14141c" : "#d1ffffff");
        return Object.assign({}, Config.colors, {
            text,
            subtext: text,
            muted: Qt.alpha(text, 0.9),
            surface: isLight ? "#14141c" : "#ffffff",
            field: box,
            box,
            button: box,
            chip: box
        });
    }

    readonly property var options: Config.options.background
    readonly property bool overDesktop: background.kind === "desktop"
    readonly property bool hasPicture: ["image", "animated", "video"].includes(background.kind)
    // videos aren't looked at
    readonly property bool measures: hasPicture && background.kind !== "video" && area.width > 0
    readonly property color light: overDesktop ? "#ffffff" : Config.dark ? Config.colors.text : Config.colors.background
    readonly property color dark: Config.dark ? Config.colors.background : Config.colors.text
    readonly property bool isLight: options.text !== "auto" ? options.text === "light"
        : overDesktop || Config.dark ? true
        : !hasPicture ? false
        // dark text only where light text needs clearly more dimming
        : !measured || measured.dark >= measured.light - 0.1

    // how much each needs, once the picture has been looked at
    property var measured: null
    readonly property string source: measures ? Config.fileUrl(background.path) : ""
    readonly property string wanted: [source, options.fill, area, light, dark, width, height].join()
    onWantedChanged: canvas.requestPaint()

    // a small copy of the screen
    Canvas {
        id: canvas
        width: 192
        height: 108
        opacity: 0
        renderStrategy: Canvas.Immediate
        onImageLoaded: requestPaint()
        onPaint: {
            const source = root.source;
            if (source === "" || root.width === 0 || isImageError(source))
                return;
            if (!isImageLoaded(source)) {
                loadImage(source, Qt.size(384, 384));
                return;
            }
            const context = getContext("2d");
            const picture = context.createImageData(source);
            const place = Contrast.placed(root.options.fill, picture.width, picture.height,
                                          root.width, root.height, width, height);
            context.fillStyle = Config.colors.behind;
            context.fillRect(0, 0, width, height);
            context.drawImage(source, place.x, place.y, place.width, place.height);
            const area = root.area;
            const pixels = context.getImageData(area.x / 100 * width, area.y / 100 * height,
                                                area.width / 100 * width, area.height / 100 * height).data;
            root.measured = {
                light: Contrast.dimming(pixels, root.light, Qt.color("#000000")),
                dark: Contrast.dimming(pixels, root.dark, root.light)
            };
        }
    }
}
