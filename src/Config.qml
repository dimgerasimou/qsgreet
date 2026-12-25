// SPDX-License-Identifier: GPL-3.0-or-later
// Settings, read from /etc/qsgreet/config.json (or $QSGREET_CONFIG).
// Every key is optional: anything missing falls back to the defaults below.
// The file is watched, so edits show up without restarting.
// The lock screen reads the same file, then ~/.config/qsgreet/lock.json for
// what should be different there.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string path: Quickshell.env("QSGREET_CONFIG") || "/etc/qsgreet/config.json"

    // This is the lock screen (lock.qml), not the greeter.
    readonly property bool locker: Quickshell.env("QSGREET_LOCK") === "1"
    readonly property string lockPath: !locker ? ""
        : (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/qsgreet/lock.json"
    property var _lock: ({})

    // Where the last user and session are remembered (created by the
    // tmpfiles rule, writable by the greeter user). Not configurable.
    readonly property string stateFile: "/var/cache/qsgreet/state"

    // True once the config and the theme have been read (or found missing).
    // Until then every value below is a default, e.g. an empty wallpaper.
    readonly property bool loaded: _configLoaded && (_themeLoaded || themePath === "") && (_lockLoaded || !locker)
    property bool _configLoaded: false
    property bool _themeLoaded: false
    property bool _lockLoaded: false

    // Theme overlay (see "theme" below): the look keys it sets win over the
    // config, so another tool can restyle the greeter without touching /etc.
    readonly property string themePath: json.theme
    readonly property string themeDir: themePath.substring(0, themePath.lastIndexOf("/"))
    property var theme: ({})
    readonly property bool _themeWallpaper: "wallpaper" in theme || "wallpapers" in theme

    // what the lock screen's own file says, else the theme, else the config
    function pick(key) {
        return _lock[key] ?? theme[key] ?? json[key];
    }

    // The desktop, blurred, behind the lock screen. Anything can be on it,
    // so the text is white and DesktopBackground darkens what is too bright.
    readonly property bool desktop: locker && pick("background") === "desktop"

    readonly property string layout: pick("layout")
    readonly property list<string> styles: ["classic", "top", "corner", "stack", "panel"]
    readonly property string style: styles.includes(pick("style")) ? pick("style") : "classic"
    readonly property string primary: pick("primary")
    readonly property bool quietSession: json.quietSession
    readonly property int idleTimeout: pick("idleTimeout")
    readonly property bool showHostname: pick("showHostname")
    readonly property bool showBattery: pick("showBattery")
    // only lock.json can show them on the lock screen: anyone could switch
    // off a computer with work still open
    readonly property bool showPower: locker ? (_lock.showPower ?? false) : json.showPower
    readonly property string avatar: pick("avatar")
    readonly property bool allowEmptyPassword: pick("allowEmptyPassword")
    readonly property string wallpaper: pick("wallpaper")
    // whoever sets a wallpaper also replaces the per-monitor ones below it
    readonly property var wallpapers: "wallpaper" in _lock || "wallpapers" in _lock ? (_lock.wallpapers ?? {})
        : _themeWallpaper ? (theme.wallpapers ?? {}) : json.wallpapers
    readonly property string wallpaperFill: pick("wallpaperFill")
    readonly property real wallpaperBlur: pick("wallpaperBlur")
    readonly property bool gradient: pick("gradient")
    readonly property real dim: desktop ? (_lock.dim ?? 0) : pick("dim")
    readonly property int blurMax: pick("blur")
    readonly property int radius: pick("radius")
    readonly property real scale: Math.min(3, Math.max(0.3, pick("scale")))
    readonly property string font: pick("font")
    readonly property string iconFont: pick("iconFont")
    readonly property string clock: pick("clock")
    readonly property string timeFormat: pick("timeFormat")
    readonly property string dateFormat: pick("dateFormat")
    readonly property var colors: {
        const c = json.colors;
        const t = Object.assign({}, theme.colors, _lock.colors);
        return {
            background: t.background ?? c.background,
            surface: t.surface ?? c.surface,
            field: t.field ?? c.field,
            hover: t.hover ?? c.hover,
            muted: t.muted ?? c.muted,
            subtext: t.subtext ?? c.subtext,
            text: t.text ?? c.text,
            accent: t.accent ?? c.accent,
            error: t.error ?? c.error,
            fieldBox: t.field ?? c.field,
            box: alpha(t.field ?? c.field, 0.6),
            button: alpha(t.surface ?? c.surface, 0.45),
            chip: "transparent"
        };
    }

    // The same for what sits on the wallpaper itself: text in "wallText",
    // and boxes dark or light enough behind it to read on any picture.
    readonly property color wallText: _lock.colors?.wallText || (desktop ? "#ffffff"
        : theme.colors?.wallText || json.colors.wallText || colors.text)
    readonly property color wallTint: _lock.colors?.wallTint || (desktop ? "#000000"
        : theme.colors?.wallTint || json.colors.wallTint || colors.background)
    readonly property var wallColors: {
        const light = 0.299 * wallText.r + 0.587 * wallText.g + 0.114 * wallText.b > 0.5;
        // with blur, Frost makes the background fit the text
        const box = blurMax > 0 ? (light ? "#0dffffff" : "#40ffffff")
                                : (light ? "#8c14141c" : "#d1ffffff");
        return Object.assign({}, colors, {
            text: wallText,
            subtext: wallText,
            muted: alpha(wallText, 0.9),
            hover: light ? "#14141c" : "#ffffff",
            fieldBox: box,
            box: box,
            button: box,
            chip: box
        });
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
            for (const k of ["background", "surface", "field", "hover", "muted", "subtext", "text", "accent", "error", "wallText", "wallTint"])
                if (isColor(t.colors[k]))
                    out.colors[k] = t.colors[k];
        }
        for (const k of ["font", "iconFont"])
            if (typeof t[k] === "string" && t[k] !== "")
                out[k] = t[k];
        if (["crop", "fit", "stretch"].includes(t.wallpaperFill))
            out.wallpaperFill = t.wallpaperFill;
        if (styles.includes(t.style))
            out.style = t.style;
        if (["solid", "glass"].includes(t.clock))
            out.clock = t.clock;
        if (typeof t.gradient === "boolean")
            out.gradient = t.gradient;
        num("dim", 0, 1);
        num("wallpaperBlur", 0, 1);
        num("blur", 0, 128);
        num("radius", 0, 64);
        num("scale", 0.3, 3);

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
            // Where things go: "classic" (a card in the middle), "top" (clock
            // at the top, login at the bottom), "corner" (clock bottom left,
            // login bottom right), "stack" (hours over minutes beside the
            // login) or "panel" (everything on one panel on the left).
            property string style: "classic"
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
            // the suspend, reboot and power off buttons (not on the lock
            // screen, unless lock.json says so)
            property bool showPower: true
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
            // Lock screen only: "wallpaper", or "desktop" for the blurred
            // windows that were open.
            property string background: "wallpaper"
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
            property real dim: 0.3          // 0 = none, 1 = only wallTint
            property int blur: 64           // blur strength behind the form
            property int radius: 18         // corner radius of the form

            // size of everything: 0.9 = 10% smaller, 1.2 = 20% bigger
            property real scale: 1
            property string font: "sans-serif"
            property string iconFont: "Symbols Nerd Font"
            // the clock and date on the wallpaper: "solid", or "glass" with
            // the blurred wallpaper showing through
            property string clock: "solid"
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
                // text on the wallpaper, and the colour "dim" lays over
                // it; empty = text and background
                property string wallText: ""
                property string wallTint: ""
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

    FileView {
        path: root.lockPath
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root._lock = JSON.parse(text()) ?? {};
            } catch (e) {
                console.warn(`qsgreet: ignoring ${root.lockPath}: ${e}`);
                root._lock = {};
            }
            root._lockLoaded = true;
        }
        onLoadFailed: {
            root._lock = {};
            root._lockLoaded = true;
        }
    }
}
