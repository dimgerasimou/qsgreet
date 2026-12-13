// SPDX-License-Identifier: GPL-3.0-or-later
// The card: user, password, session. Sits over a blurred copy of the
// wallpaper. Keys: Enter logs in, Esc clears, Up/Down switch user,
// Tab/Shift+Tab switch session.

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

FocusScope {
    id: form

    // the wallpaper item to blur behind the card
    required property Item backdrop
    // only the form on the primary monitor takes keys; in the mirror
    // layout the others show the same state
    property bool interactive: true

    width: 400
    height: column.implicitHeight + 56

    // ---- blurred backdrop, clipped to the card's rounded shape ----
    Item {
        id: blurArea
        anchors.fill: parent
        clip: true
        visible: false
        layer.enabled: true

        MultiEffect {
            source: form.backdrop
            x: -form.x - shake.x
            y: -form.y
            width: form.backdrop.width
            height: form.backdrop.height
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1.0
            blurMax: Config.blurMax
        }
    }

    Rectangle {
        id: shape
        anchors.fill: parent
        radius: Config.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: blurArea
        maskEnabled: true
        maskSource: shape
    }

    Rectangle {
        anchors.fill: parent
        radius: Config.radius
        color: Config.alpha(Config.colors.surface, 0.55)
        border.width: 2
        border.color: Config.alpha(Config.colors.accent, 0.8)
    }

    transform: Translate { id: shake }

    // Qt has no way to ask for the Caps Lock state, so guess it from the
    // keys: a letter whose case doesn't match Shift means Caps Lock is on.
    // The Caps Lock key itself flips the guess until the next letter.
    function guessCapsLock(event) {
        if (event.key === Qt.Key_CapsLock) {
            Auth.capsLock = !Auth.capsLock;
            return;
        }
        const t = event.text;
        if (t.length !== 1 || t.toLowerCase() === t.toUpperCase())
            return;  // not a letter
        const upper = t !== t.toLowerCase();
        const shift = (event.modifiers & Qt.ShiftModifier) !== 0;
        Auth.capsLock = upper !== shift;
    }

    SequentialAnimation {
        id: shakeAnim
        loops: 2
        NumberAnimation { target: shake; property: "x"; to: 12; duration: 50 }
        NumberAnimation { target: shake; property: "x"; to: -12; duration: 100 }
        NumberAnimation { target: shake; property: "x"; to: 0; duration: 50 }
    }

    Connections {
        target: Auth
        function onFailed() {
            shakeAnim.restart();
        }
    }

    // ---- content ----
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 28
        spacing: 16

        // user (arrows only when there is more than one)
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            IconButton {
                visible: Users.list.length > 1
                icon: "󰅁"
                size: 32
                onClicked: Auth.nextUser(-1)
            }

            Avatar {
                user: Auth.user
            }

            Text {
                text: Auth.user?.name ?? "No users"
                color: Config.colors.text
                font.family: Config.font
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }

            IconButton {
                visible: Users.list.length > 1
                icon: "󰅂"
                size: 32
                onClicked: Auth.nextUser(1)
            }
        }

        // password
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 12
            color: Config.colors.field
            border.width: 2
            border.color: Auth.busy ? Config.colors.muted
                        : form.interactive ? Config.colors.accent
                        : "transparent"

            Behavior on border.color { ColorAnimation { duration: 120 } }

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                readOnly: Auth.busy || !form.interactive
                focus: form.interactive
                cursorVisible: form.interactive && activeFocus
                text: Auth.input
                onTextEdited: Auth.input = text
                color: Config.colors.text
                selectionColor: Config.colors.accent
                font.family: Config.font
                font.pixelSize: 18
                clip: true

                onAccepted: Auth.login(Auth.input)

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        if (!Auth.available && Auth.input === "") Qt.quit();  // leave the preview
                        Auth.input = "";
                    } else if (event.key === Qt.Key_Up) {
                        Auth.nextUser(-1);
                    } else if (event.key === Qt.Key_Down) {
                        Auth.nextUser(1);
                    } else if (event.key === Qt.Key_Tab) {
                        Auth.nextSession(1);
                    } else if (event.key === Qt.Key_Backtab) {
                        Auth.nextSession(-1);
                    } else {
                        form.guessCapsLock(event);
                        return;
                    }
                    event.accepted = true;
                }

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: Auth.input === ""
                    text: Auth.busy ? "Logging in…" : "Password"
                    color: Config.colors.muted
                    font: password.font
                }
            }
        }

        // Caps Lock warning
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            visible: Auth.capsLock && !Auth.busy
            spacing: 6

            Text {
                text: "󰘲"
                color: Config.colors.subtext
                font.family: Config.iconFont
                font.pixelSize: 16
            }

            Text {
                text: "Caps Lock is on"
                color: Config.colors.subtext
                font.family: Config.font
                font.pixelSize: 14
            }
        }

        // errors
        Text {
            Layout.fillWidth: true
            visible: Auth.message !== ""
            text: Auth.message
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: Config.colors.error
            font.family: Config.font
            font.pixelSize: 14
        }

        // session
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            IconButton {
                icon: "󰅁"
                size: 28
                visible: Sessions.list.length > 1
                onClicked: Auth.nextSession(-1)
            }

            Text {
                text: Auth.session?.name ?? "No sessions"
                color: Config.colors.subtext
                font.family: Config.font
                font.pixelSize: 15
            }

            IconButton {
                icon: "󰅂"
                size: 28
                visible: Sessions.list.length > 1
                onClicked: Auth.nextSession(1)
            }
        }
    }
}
