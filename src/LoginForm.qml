// SPDX-License-Identifier: GPL-3.0-or-later
// The card: picture and name, password with a login button, session
// dropdown. Sits over a blurred copy of the wallpaper. Keys: Enter logs in,
// Esc clears (or closes the dropdown), Up/Down switch user, Tab/Shift+Tab
// switch session.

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
    // the session list is open
    property bool sessionsOpen: false
    // the password field looks focused. A click elsewhere (also on the user
    // arrows or the session list) clears it, but the field keeps the
    // keyboard: the next key (or a click on it) brings it back.
    property bool fieldActive: true

    width: 460
    height: column.implicitHeight + 2 * column.anchors.margins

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

    function submit() {
        sessionsOpen = false;
        if (Auth.input !== "" || Config.allowEmptyPassword)
            Auth.login(Auth.input);
        password.forceActiveFocus();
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

    // a click anywhere else closes the session list and unfocuses the field
    MouseArea {
        parent: form.parent
        anchors.fill: parent
        z: -1
        onClicked: {
            form.sessionsOpen = false;
            form.fieldActive = false;
        }
    }

    // While the session list is open, any press outside it (also on a button
    // or the password field) closes it. The press isn't used up: it still
    // reaches whatever is under it.
    MouseArea {
        parent: form.parent
        anchors.fill: parent
        z: 1000
        enabled: form.sessionsOpen
        // a MouseArea shows the arrow by default, even when disabled, and
        // this one is on top of everything: without this no button or field
        // underneath could set its own cursor
        cursorShape: undefined
        onPressed: mouse => {
            mouse.accepted = false;
            const over = item => item.contains(mapToItem(item, mouse.x, mouse.y));
            if (!over(popup) && !over(combo))
                form.sessionsOpen = false;
        }
    }

    // ---- content ----
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 36
        spacing: 16

        Avatar {
            Layout.alignment: Qt.AlignHCenter
            user: Auth.user
            size: 104
        }

        // name (arrows only when there is more than one user)
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 8
            spacing: 8

            IconButton {
                visible: Users.list.length > 1
                icon: "󰅁"
                size: 32
                onClicked: {
                    form.fieldActive = false;
                    Auth.nextUser(-1);
                }
            }

            Text {
                text: Auth.user?.name ?? "No users"
                color: Config.colors.text
                font.family: Config.font
                font.pixelSize: 24
                font.weight: Font.DemiBold
            }

            IconButton {
                visible: Users.list.length > 1
                icon: "󰅂"
                size: 32
                onClicked: {
                    form.fieldActive = false;
                    Auth.nextUser(1);
                }
            }
        }

        // password, with the login button inside on the right
        Rectangle {
            id: field
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            radius: 14
            color: Config.colors.field
            border.width: 2
            border.color: Auth.busy ? Config.colors.muted
                        : !form.interactive ? "transparent"
                        : form.fieldActive ? Config.colors.accent
                        : Config.alpha(Config.colors.subtext, 0.25)

            Behavior on border.color { ColorAnimation { duration: 120 } }

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: go.width + 16
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                readOnly: Auth.busy || !form.interactive
                focus: form.interactive
                cursorVisible: form.interactive && activeFocus && form.fieldActive
                text: Auth.input
                onTextEdited: {
                    Auth.input = text;
                    form.sessionsOpen = false;
                }
                color: Config.colors.text
                selectionColor: Config.colors.accent
                font.family: Config.font
                font.pixelSize: 18
                clip: true

                onAccepted: form.submit()

                Keys.onPressed: event => {
                    form.fieldActive = true;
                    if (event.key === Qt.Key_Escape) {
                        if (form.sessionsOpen) {
                            form.sessionsOpen = false;
                        } else {
                            if (!Auth.available && Auth.input === "") Qt.quit();  // leave the preview
                            Auth.input = "";
                        }
                    } else if (event.key === Qt.Key_Up) {
                        if (form.sessionsOpen) Auth.nextSession(-1);
                        else Auth.nextUser(-1);
                    } else if (event.key === Qt.Key_Down) {
                        if (form.sessionsOpen) Auth.nextSession(1);
                        else Auth.nextUser(1);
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

            // The whole field (up to the login button) shows the text cursor,
            // also its padding. A click focuses the field again; the press
            // still reaches the text input underneath (cursor placement etc.).
            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: go.width + go.anchors.rightMargin
                enabled: form.interactive
                cursorShape: Qt.IBeamCursor
                onPressed: mouse => {
                    form.fieldActive = true;
                    password.forceActiveFocus();
                    mouse.accepted = false;
                }
            }

            // login button
            Rectangle {
                id: go
                readonly property bool ready: (Auth.input !== "" || Config.allowEmptyPassword) && !Auth.busy && form.interactive

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 8
                width: 40
                height: 40
                radius: field.radius - 6
                color: !ready ? Config.alpha(Config.colors.accent, 0.25)
                     : goMouse.pressed ? Qt.darker(Config.colors.accent, 1.2)
                     : goMouse.containsMouse ? Qt.lighter(Config.colors.accent, 1.1)
                     : Config.colors.accent

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "󰁔"
                    color: go.ready ? Config.colors.surface : Config.colors.muted
                    font.family: Config.iconFont
                    font.pixelSize: 20
                }

                MouseArea {
                    id: goMouse
                    anchors.fill: parent
                    enabled: go.ready
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: form.submit()
                }
            }
        }

        // session dropdown
        Rectangle {
            id: combo
            readonly property bool canOpen: form.interactive && Sessions.list.length > 1

            // the open list stays above the messages below the box
            z: 1

            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 14
            color: comboMouse.containsMouse ? Config.alpha(Config.colors.hover, 0.6)
                                            : Config.alpha(Config.colors.field, 0.6)
            border.width: 1
            border.color: form.sessionsOpen ? Config.colors.accent
                                            : Config.alpha(Config.colors.subtext, 0.25)

            Behavior on color { ColorAnimation { duration: 120 } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 14
                spacing: 10

                Text {
                    text: "󰍹"
                    color: Config.colors.subtext
                    font.family: Config.iconFont
                    font.pixelSize: 18
                }

                Text {
                    Layout.fillWidth: true
                    text: Auth.session?.name ?? "No sessions"
                    elide: Text.ElideRight
                    color: Config.colors.text
                    font.family: Config.font
                    font.pixelSize: 16
                }

                Text {
                    visible: combo.canOpen
                    text: "󰅀"
                    color: Config.colors.subtext
                    font.family: Config.iconFont
                    font.pixelSize: 18
                    rotation: form.sessionsOpen ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: 150 } }
                }
            }

            MouseArea {
                id: comboMouse
                anchors.fill: parent
                enabled: combo.canOpen
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    form.sessionsOpen = !form.sessionsOpen;
                    form.fieldActive = false;
                    password.forceActiveFocus();
                }
            }

            // the list, under the box (may hang below the card)
            Rectangle {
                id: popup
                visible: opacity > 0
                opacity: form.sessionsOpen ? 1 : 0
                z: 10
                // below the box, or above it when the screen ends first
                y: form.sessionsOpen && opensUp() ? -height - 6 : combo.height + 6

                function opensUp() {
                    const bottom = combo.mapToItem(form.parent, 0, combo.height).y;
                    return bottom + 6 + height > form.parent.height - 24;
                }
                width: combo.width
                height: list.contentHeight + 12
                radius: combo.radius
                color: Config.alpha(Config.colors.surface, 0.97)
                border.width: 1
                border.color: Config.alpha(Config.colors.accent, 0.6)

                Behavior on opacity { NumberAnimation { duration: 120 } }

                ListView {
                    id: list
                    anchors.fill: parent
                    anchors.margins: 6
                    interactive: contentHeight > height
                    clip: true
                    model: Sessions.list

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool current: index === Auth.sessionIndex

                        width: ListView.view.width
                        height: 40
                        radius: combo.radius - 6
                        color: current ? Config.alpha(Config.colors.accent, 0.25)
                             : itemMouse.containsMouse ? Config.alpha(Config.colors.hover, 0.8)
                             : "transparent"

                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: Text.AlignVCenter
                            text: modelData.name
                            elide: Text.ElideRight
                            color: current ? Config.colors.accent : Config.colors.text
                            font.family: Config.font
                            font.pixelSize: 15
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Auth.sessionIndex = index;
                                form.sessionsOpen = false;
                                form.fieldActive = false;
                                password.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }

        // under everything, so the fields above never move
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
    }
}
