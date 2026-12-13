// SPDX-License-Identifier: GPL-3.0-or-later
// One full-screen surface on one monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win

    required property var modelData
    // the primary monitor takes the keyboard (and shows the form)
    property bool main: false
    readonly property bool showForm: main || Config.layout === "mirror"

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

        // Everything fades in together once the background is ready, so the
        // form never shows up before the wallpaper. Once shown it stays
        // shown; if the background takes too long (or fails), show anyway.
        // After a successful login it fades back out to the window colour.
        property bool revealed: false
        opacity: revealed && !Auth.leaving ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Connections {
            target: background
            function onReadyChanged() {
                if (background.ready) content.revealed = true;
            }
        }

        Timer {
            interval: 1500
            running: !content.revealed
            onTriggered: content.revealed = true
        }

        Background {
            id: background
            anchors.fill: parent
            pixelWidth: Math.round(win.modelData.width * win.modelData.devicePixelRatio)
            pixelHeight: Math.round(win.modelData.height * win.modelData.devicePixelRatio)
            Component.onCompleted: if (ready) content.revealed = true
        }

        Rectangle {
            anchors.fill: parent
            color: Config.colors.background
            opacity: Config.dim
        }

        Clock {
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.showForm ? parent.height * 0.16 : (parent.height - height) / 2
            scale: Math.max(0.6, win.height / 1080)
            transformOrigin: Item.Top
        }

        LoginForm {
            visible: win.showForm
            focus: win.main
            interactive: win.main
            backdrop: background
            anchors.horizontalCenter: parent.horizontalCenter
            // a bit above the middle: the card is taller than it used to be
            y: parent.height * 0.44
        }

        InfoBar {
            visible: win.showForm
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.verticalCenter: power.verticalCenter
        }

        PowerButtons {
            id: power
            visible: win.showForm
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 32
        }
    }
}
