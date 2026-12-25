// SPDX-License-Identifier: GPL-3.0-or-later
// Everything on one monitor, for the greeter and the lock screen.

import QtQuick
import QtQuick.Effects
import Quickshell

FocusScope {
    id: root

    // the monitor (a Quickshell screen)
    required property var monitor
    // the primary one: shows the form
    property bool main: false
    readonly property bool showForm: main || Config.layout === "mirror"
    // Everything fades in together once the background is ready, so the
    // form never shows up before the wallpaper. Once shown it stays
    // shown; if the background takes too long (or fails), show anyway.
    // After a successful login it fades back out to black, or to the
    // desktop when that is behind the lock screen.
    property bool revealed: false
    property real shown: revealed && !Auth.leaving ? 1 : 0
    readonly property bool overDesktop: background.kind === "desktop"

    Behavior on shown { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    focus: true

    Connections {
        target: background
        function onReadyChanged() {
            if (background.ready) root.revealed = true;
        }
    }

    Timer {
        interval: 1500
        running: !root.revealed
        onTriggered: root.revealed = true
    }

    // The compositor starts with the cursor hidden (cursor.invisible in
    // hyprland.lua), so it doesn't sit on a half-ready screen. Show it
    // once there is something to point at. Not in the preview.
    onRevealedChanged: {
        if (revealed && Auth.available && !Config.locker)
            Quickshell.execDetached(["hyprctl", "eval",
                "hl.config({ cursor = { invisible = false } })"]);
    }

    Item {
        anchors.fill: parent
        opacity: root.overDesktop ? 1 : root.shown

        Item {
            id: scenery
            anchors.fill: parent

            // the theme colour, for a plain background (no wallpaper/gradient)
            Rectangle {
                anchors.fill: parent
                color: Config.colors.background
            }

            Background {
                id: background
                anchors.fill: parent
                pixelWidth: Math.round(root.monitor.width * root.monitor.devicePixelRatio)
                pixelHeight: Math.round(root.monitor.height * root.monitor.devicePixelRatio)
                monitor: root.monitor
                reveal: root.shown
                Component.onCompleted: if (ready) root.revealed = true
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Config.wallTint
            opacity: Config.dim * (root.overDesktop ? root.shown : 1)
        }

        // the background without the tint, blurred once for everything
        // see-through on it
        MultiEffect {
            id: frost
            anchors.fill: parent
            source: scenery
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            // less than behind the form: across something this small, more
            // would leave a single colour
            blurMax: Config.blurMax * 0.35
            visible: false
            layer.enabled: true
        }

        // everything else is up to the style
        Loader {
            id: styleLoader
            anchors.fill: parent
            opacity: root.overDesktop ? root.shown : 1
            focus: root.showForm
            Component.onCompleted: load()

            function load() {
                setSource(`Style${Config.style[0].toUpperCase()}${Config.style.slice(1)}.qml`, {
                    // a locked session has a keyboard on every monitor
                    main: Qt.binding(() => root.main || Config.locker),
                    showForm: Qt.binding(() => root.showForm),
                    backdrop: background,
                    frost: frost
                });
            }

            Connections {
                target: Config
                function onStyleChanged() { styleLoader.load(); }
            }
        }
    }

    // When locked, the keys go to the monitor with the cursor. On one
    // without the form, this passes them on to it.
    TextInput {
        enabled: Config.locker && !root.showForm
        focus: enabled
        opacity: 0
        echoMode: TextInput.Password
        readOnly: Auth.busy
        text: Auth.input
        onTextEdited: Auth.input = text
        onAccepted: Auth.submit()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape)
                Auth.input = "";
            else
                Auth.guessCapsLock(event);
        }
    }
}
