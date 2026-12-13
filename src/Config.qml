// SPDX-License-Identifier: GPL-3.0-or-later
// Settings, read from /etc/qsgreet/config.json (or $QSGREET_CONFIG).
// Every key is optional: anything missing falls back to the defaults below.
// The file is watched, so edits show up without restarting.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string path: Quickshell.env("QSGREET_CONFIG") || "/etc/qsgreet/config.json"

    // Where the last user and session are remembered (created by the
    // tmpfiles rule, writable by the greeter user). Not configurable.
    readonly property string stateFile: "/var/cache/qsgreet/state"

    // True once the config and the theme have been read (or found missing).
    // Until then every value below is a default, e.g. an empty wallpaper.
    readonly property bool loaded: _configLoaded && (_themeLoaded || themePath === "")
    property bool _configLoaded: false
    property bool _themeLoaded: false

    // Theme overlay (see "theme" below): the look keys it sets win over the
    // config, so another tool can restyle the greeter without touching /etc.
    readonly property string themePath: json.theme
    readonly property string themeDir: themePath.substring(0, themePath.lastIndexOf("/"))
    property var theme: ({})
    readonly property bool _themeWallpaper: "wallpaper" in theme || "wallpapers" in theme

    readonly property string layout: json.layout
    readonly property string primary: json.primary
    readonly property bool quietSession: json.quietSession
    readonly property int idleTimeout: json.idleTimeout
    readonly property bool showHostname: json.showHostname
    readonly property bool showBattery: json.showBattery
    readonly property string avatar: json.avatar
    readonly property bool allowEmptyPassword: json.allowEmptyPassword
    readonly property string wallpaper: theme.wallpaper ?? json.wallpaper
    // a theme with its own wallpaper replaces the config's per-monitor ones
    readonly property var wallpapers: _themeWallpaper ? (theme.wallpapers ?? {}) : json.wallpapers
    readonly property string wallpaperFill: theme.wallpaperFill ?? json.wallpaperFill
    readonly property real wallpaperBlur: theme.wallpaperBlur ?? json.wallpaperBlur
    readonly property bool gradient: theme.gradient ?? json.gradient
    readonly property real dim: theme.dim ?? json.dim
    readonly property int blurMax: theme.blur ?? json.blur
    readonly property int radius: theme.radius ?? json.radius
    readonly property string font: theme.font ?? json.font
    readonly property string iconFont: theme.iconFont ?? json.iconFont
    readonly property string timeFormat: json.timeFormat
    readonly property string dateFormat: json.dateFormat
    readonly property var colors: {
        const c = json.colors;
        const t = theme.colors ?? {};
        return {
            background: t.background ?? c.background,
            surface: t.surface ?? c.surface,
            field: t.field ?? c.field,
            hover: t.hover ?? c.hover,
            muted: t.muted ?? c.muted,
            subtext: t.subtext ?? c.subtext,
            text: t.text ?? c.text,
            accent: t.accent ?? c.accent,
            error: t.error ?? c.error
        };
    }

    // The wallpaper for one monitor: its entry in "wallpapers" (by output
    // name, e.g. "DP-1", or part of the model, e.g. "ULTRAGEAR"), else
    // "wallpaper".
    function wallpaperFor(monitor) {
        const map = wallpapers ?? {};
        const name = monitor?.name ?? "";
        const model = (monitor?.model ?? "").toLowerCase();
        if (name in map)
            return map[name];
        for (const key in map) {
            if (key !== "" && model.includes(key.toLowerCase()))
                return map[key];
        }
        return wallpaper;
    }

    // a file path as a URL for Image/Video sources, with characters like
    // "#", "%" or spaces escaped ("file://" + path breaks on those)
    function fileUrl(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }

    // Read theme.json, keeping only the look keys with sane values, so a
    // broken or hostile theme can't do more than restyle the greeter.
    function parseTheme(text) {
        let t;
        try {
            t = JSON.parse(text);
        } catch (e) {
            console.warn(`qsgreet: ignoring ${themePath}: ${e}`);
            return {};
        }
        if (typeof t !== "object" || t === null || Array.isArray(t))
            return {};

        const out = {};
        const isColor = v => typeof v === "string" && /^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(v);
        const num = (k, min, max) => {
            if (typeof t[k] === "number" && isFinite(t[k]))
                out[k] = Math.min(max, Math.max(min, t[k]));
        };

        if (typeof t.colors === "object" && t.colors !== null) {
            out.colors = {};
            for (const k of ["background", "surface", "field", "hover", "muted", "subtext", "text", "accent", "error"])
                if (isColor(t.colors[k]))
                    out.colors[k] = t.colors[k];
        }
        for (const k of ["font", "iconFont"])
            if (typeof t[k] === "string" && t[k] !== "")
                out[k] = t[k];
        if (["crop", "fit", "stretch"].includes(t.wallpaperFill))
            out.wallpaperFill = t.wallpaperFill;
        if (typeof t.gradient === "boolean")
            out.gradient = t.gradient;
        num("dim", 0, 1);
        num("wallpaperBlur", 0, 1);
        num("blur", 0, 128);
        num("radius", 0, 64);

        const wall = themeFile(t.wallpaper);
        if (wall !== null)
            out.wallpaper = wall;
        if (typeof t.wallpapers === "object" && t.wallpapers !== null) {
            out.wallpapers = {};
            for (const k in t.wallpapers) {
                const p = themeFile(t.wallpapers[k]);
                if (p !== null)
                    out.wallpapers[k] = p;
            }
        }
        return out;
    }

    // A wallpaper named in the theme: a plain file name inside the theme
    // folder (no paths, so it can't point elsewhere), and an image or GIF,
    // not a video. "" = no wallpaper. null = rejected.
    function themeFile(name) {
        if (name === "")
            return "";
        if (typeof name !== "string" || name.includes("/") || name.startsWith(".")
                || !/\.(png|jpe?g|webp|gif|bmp)$/i.test(name)) {
            if (name !== undefined)
                console.warn(`qsgreet: ignoring theme wallpaper ${JSON.stringify(name)}`);
            return null;
        }
        return themeDir + "/" + name;
    }

    // colour from the config (a string like "#89b4fa") with a new alpha
    function alpha(c, a) {
        const q = Qt.darker(c, 1.0);
        return Qt.rgba(q.r, q.g, q.b, a);
    }

    FileView {
        path: root.path
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root._configLoaded = true
        onLoadFailed: root._configLoaded = true

        JsonAdapter {
            id: json

            // "main": login form on the primary monitor only, clock on the
            // others. "mirror": the form on every monitor.
            property string layout: "main"
            // Primary monitor: an output name ("DP-1") or part of its model
            // ("ULTRAGEAR"). Empty = the biggest monitor. Gets the keyboard
            // and the cursor.
            property string primary: ""

            // Send the session's console output to /dev/null, so it doesn't
            // flash on the screen between the greeter and the desktop.
            property bool quietSession: true
            // Seconds without input before the monitors turn off; 0 = never.
            property int idleTimeout: 300
            // bottom-left corner: machine name, battery (laptops only)
            property bool showHostname: true
            property bool showBattery: true
            // users without a picture: "initial" (first letter on an accent
            // circle) or "icon" (an outline person)
            property string avatar: "initial"
            // Let Enter log in with an empty password (for users without
            // one). Off by default: a stray Enter would count as a failed
            // attempt, and faillock locks the account after a few.
            property bool allowEmptyPassword: false

            // Background: image, GIF/WebP or video (mp4, webm, mkv, mov);
            // must be readable by the greeter user. Empty = plain colour.
            property string wallpaper: ""
            // per monitor, overriding "wallpaper": { "DP-1": "/path", ... };
            // keys are output names or part of the model, like "primary"
            property var wallpapers: ({})
            // how it fills the screen: "crop", "fit" (borders in the
            // background colour) or "stretch"
            property string wallpaperFill: "crop"
            // blur the wallpaper itself, 0 (off) to 1
            property real wallpaperBlur: 0
            // with no wallpaper: a gradient from the colours below (true)
            // or the plain background colour (false)
            property bool gradient: true
            property real dim: 0.3          // 0 = none, 1 = black
            property int blur: 64           // blur strength behind the form
            property int radius: 18         // corner radius of the form

            property string font: "sans-serif"
            property string iconFont: "Symbols Nerd Font"
            property string timeFormat: "HH:mm"         // Qt date/time format
            property string dateFormat: "dddd d MMMM"

            // Theme overlay written by another tool (e.g. a theme switcher):
            // its colours, fonts, wallpaper and other look keys win over
            // this file. "" = off. See the README for the format.
            property string theme: "/var/lib/qsgreet/theme/theme.json"

            // Catppuccin Mocha, blue accent
            property JsonObject colors: JsonObject {
                property string background: "#11111b"   // behind / dimming the wallpaper
                property string surface: "#1e1e2e"      // the form card
                property string field: "#313244"        // password field
                property string hover: "#45475a"        // hovered buttons
                property string muted: "#6c7086"        // placeholder text
                property string subtext: "#a6adc8"      // date, session
                property string text: "#cdd6f4"
                property string accent: "#89b4fa"
                property string error: "#f38ba8"
            }
        }
    }

    FileView {
        path: root.themePath
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.theme = root.parseTheme(text());
            root._themeLoaded = true;
        }
        onLoadFailed: {
            root.theme = ({});
            root._themeLoaded = true;
        }
    }
}
