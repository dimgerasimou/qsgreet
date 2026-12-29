// SPDX-License-Identifier: GPL-3.0-or-later
// The settings: the login screen's from /etc/qsgreet/greeter.toml, the lock
// screen's from ~/.config/qsgreet/lock.toml, and the colors and the wallpaper
// of both from /var/lib/qsgreet/theme/theme.toml. What each can have, with
// its defaults, is in src/schema.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // this is the lock screen, not the login screen
    readonly property bool locker: Quickshell.env("QSGREET_LOCK") === "1"
    // `qsgreet preview`: nobody is let in, and nothing is turned off
    readonly property bool preview: Quickshell.env("QSGREET_PREVIEW") === "1"

    // Where the last user and session are remembered (made by tmpfiles.conf).
    readonly property string stateFile: "/var/cache/qsgreet/state"

    readonly property string greeterPath: `${Quickshell.env("QSGREET_CONFIG") || "/etc/qsgreet"}/greeter.toml`
    readonly property string lockPath: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/qsgreet/lock.toml"
    readonly property string themeFolder: Quickshell.env("QSGREET_THEME") || "/var/lib/qsgreet/theme"

    readonly property var options: optionsFile.values
    readonly property var theme: themeFile.values
    readonly property bool loaded: optionsFile.loaded && themeFile.loaded

    ConfigFile {
        id: optionsFile
        name: root.locker ? "lock" : "greeter"
        path: root.locker ? root.lockPath : root.greeterPath
    }
    ConfigFile {
        id: themeFile
        name: "theme"
        path: `${root.themeFolder}/theme.toml`
    }

    readonly property color _background: theme.background
    readonly property bool dark: _background.hslLightness <= 0.5
    readonly property var colors: {
        const { background, surface, text, accent, error } = theme;
        return {
            background, surface, text, accent, error,
            behind: mix(background, "#000000", dark ? 0.42 : 0.07),
            subtext: mix(text, background, 0.2),
            muted: mix(text, background, 0.5),
            field: mix(background, text, 0.11),
            box: Qt.alpha(mix(background, text, 0.11), 0.6),
            button: Qt.alpha(background, 0.45),
            chip: "transparent"
        };
    }

    // The picture for one monitor: its own, else the one for all. One in the
    // options wins over those of the theme.
    function pictureFor(monitor) {
        const own = forMonitor(options.pictures, monitor) || options.background.picture;
        if (own)
            return own;
        const name = forMonitor(theme.wallpapers, monitor) || theme.wallpaper;
        return name ? `${themeFolder}/${name}` : "";
    }
    function forMonitor(pictures, monitor) {
        const key = Object.keys(pictures).find(k => k === monitor?.name)
            ?? Object.keys(pictures).find(k => isModel(k, monitor));
        return key === undefined ? "" : pictures[key];
    }
    function isModel(part, monitor) {
        return part !== "" && (monitor?.model ?? "").toLowerCase().includes(part.toLowerCase());
    }

    // with what "#", "%" or spaces are in a URL
    function fileUrl(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }

    // a, with some of b in it
    function mix(a, b, amount) {
        return Qt.tint(a, Qt.alpha(b, amount));
    }
}
