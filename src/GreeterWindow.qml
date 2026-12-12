// SPDX-License-Identifier: GPL-3.0-or-later
// One full-screen surface on one monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win

    required property var modelData
    // the main monitor shows the form and takes the keyboard
    property bool main: false

    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Config.colors.background

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qsgreet"
    WlrLayershell.keyboardFocus: main ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Item {
        id: content
        anchors.fill: parent

        // Decoded once at the screen's size and drawn by the GPU: no
        // per-frame scaling, so it stays cheap while the greeter is up.
        Image {
            id: wallpaper
            anchors.fill: parent
            source: Config.wallpaper !== "" ? "file://" + Config.wallpaper : ""
            sourceSize.width: win.width
            sourceSize.height: win.height
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Rectangle {
            anchors.fill: parent
            color: Config.colors.background
            opacity: Config.dim
        }

        Clock {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.main ? parent.height * 0.16 : (parent.height - height) / 2
            scale: Math.max(0.6, win.height / 1080)
            transformOrigin: Item.Top
        }

        LoginForm {
            id: form
            visible: win.main
            focus: win.main
            backdrop: wallpaper
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.52
        }

        PowerButtons {
            visible: win.main
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 32
        }
    }
}
