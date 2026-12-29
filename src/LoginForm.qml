// SPDX-License-Identifier: GPL-3.0-or-later
// Picture and name, password with a login button, and whatever the style
// puts under it. Keys: Enter logs in, Esc clears (or closes the session
// list), Up/Down switch user, Tab/Shift+Tab switch session.

import QtQuick
import QtQuick.Layouts
import qs.config

FocusScope {
    id: form

    // the item that fills the window: a click on it unfocuses the field
    required property Item area
    property var colors: Config.colors
    // the picture beside the name instead of above it
    property bool beside: false
    property bool showAvatar: true
    property int avatarSize: 104
    property int align: Qt.AlignHCenter
    // corner radius of the password field
    property int fieldRadius: 14
    // more items, under the password (the session box)
    default property alias extra: extras.data
    // how far the shake after a wrong password has moved the form
    readonly property alias shakeX: shake.x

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
    implicitHeight: column.implicitHeight
    // with the messages under it
    readonly property real fullHeight: height + (messages.implicitHeight > 0 ? messages.implicitHeight + 8 : 0)

    transform: Translate { id: shake }

    // the keyboard goes back to the password, without the focused look
    function focusPassword() {
        fieldActive = false;
        password.forceActiveFocus();
    }

    function submit() {
        sessionsOpen = false;
        Auth.submit();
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
        parent: form.area
        anchors.fill: parent
        z: -1
        onClicked: {
            form.sessionsOpen = false;
            form.fieldActive = false;
        }
    }

    // ---- content ----
    ColumnLayout {
        id: column
        width: parent.width
        spacing: 16

        GridLayout {
            Layout.alignment: form.align
            Layout.fillWidth: form.align === Qt.AlignHCenter
            Layout.bottomMargin: form.beside ? 0 : 8
            columns: form.beside ? 2 : 1
            layoutDirection: form.align === Qt.AlignRight ? Qt.RightToLeft : Qt.LeftToRight
            columnSpacing: 14
            rowSpacing: 16

            Avatar {
                visible: form.showAvatar
                Layout.alignment: Qt.AlignCenter
                user: Auth.user
                size: form.avatarSize
            }

            // name (arrows only when there is more than one user). It sits in
            // a box as wide as the form, or the picture would move by a pixel
            // with the length of the name.
            Item {
                Layout.fillWidth: form.align === Qt.AlignHCenter
                implicitWidth: who.implicitWidth
                implicitHeight: who.implicitHeight

                Rectangle {
                    id: who
                    readonly property bool chip: form.colors.chip !== "transparent"

                    anchors.centerIn: parent
                    implicitWidth: names.implicitWidth + (chip ? 28 : 0)
                    implicitHeight: names.implicitHeight + (chip ? 10 : 0)
                    radius: height / 2
                    color: form.colors.chip
                    border.width: chip ? 1 : 0
                    border.color: Qt.alpha(form.colors.subtext, 0.25)

                    Frost { colors: form.colors }

                    RowLayout {
                        id: names
                        anchors.centerIn: parent
                        spacing: 8

                        IconButton {
                            visible: Users.list.length > 1
                            icon: "󰅁"
                            size: 32
                            colors: form.colors
                            onClicked: {
                                form.fieldActive = false;
                                Auth.nextUser(-1);
                            }
                        }

                        Text {
                            text: Auth.user?.name ?? "No users"
                            color: form.colors.text
                            font.family: Config.options.font
                            font.pixelSize: form.colors.chip === "transparent" ? 24 : 18
                            font.weight: Font.DemiBold
                        }

                        IconButton {
                            visible: Users.list.length > 1
                            icon: "󰅂"
                            size: 32
                            colors: form.colors
                            onClicked: {
                                form.fieldActive = false;
                                Auth.nextUser(1);
                            }
                        }
                    }
                }
            }
        }

        // password, with the login button inside on the right
        Rectangle {
            id: field
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            radius: form.fieldRadius
            color: form.colors.field
            border.width: 2
            border.color: Auth.busy ? form.colors.muted
                        : !form.interactive ? "transparent"
                        : form.fieldActive ? form.colors.accent
                        : Qt.alpha(form.colors.subtext, 0.25)

            Behavior on border.color { ColorAnimation { duration: 120 } }

            Frost { colors: form.colors }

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
                color: form.colors.text
                selectionColor: form.colors.accent
                font.family: Config.options.font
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
                        Auth.guessCapsLock(event);
                        return;
                    }
                    event.accepted = true;
                }

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: Auth.input === ""
                    text: Auth.busy ? (Config.locker ? "Checking…" : "Logging in…") : "Password"
                    color: form.colors.muted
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
                readonly property bool ready: (Auth.input !== "" || Config.options.form.empty_password) && !Auth.busy && form.interactive

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 8
                width: 40
                height: 40
                radius: field.radius - 6
                color: !ready ? Qt.alpha(form.colors.accent, 0.25)
                     : goMouse.pressed ? Qt.darker(form.colors.accent, 1.2)
                     : goMouse.containsMouse ? Qt.lighter(form.colors.accent, 1.1)
                     : form.colors.accent

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "󰁔"
                    color: go.ready ? Config.colors.background : form.colors.muted
                    font.family: Config.options.icon_font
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

        ColumnLayout {
            id: extras
            Layout.fillWidth: true
            visible: children.length > 0
            // an open session list stays above the messages
            z: 1
        }
    }

    // under everything and not part of the height, so the fields never move
    ColumnLayout {
        id: messages
        y: column.height + 8
        width: parent.width
        spacing: 6

        // Caps Lock warning, errors: in the theme's colors, on their own
        // background when the form sits on the wallpaper
        component Message: Rectangle {
            property string icon: ""
            property string text: ""
            property color tint: Config.colors.subtext
            readonly property bool chip: form.colors.chip !== "transparent"

            Layout.alignment: form.align
            Layout.maximumWidth: form.width
            implicitWidth: line.implicitWidth + (chip ? 28 : 0)
            implicitHeight: line.implicitHeight + (chip ? 12 : 0)
            radius: Math.min(height / 2, 16)
            color: chip ? Qt.alpha(Config.colors.background, 0.92) : "transparent"

            Row {
                id: line
                anchors.centerIn: parent
                spacing: 6

                Text {
                    visible: icon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: icon
                    color: tint
                    font.family: Config.options.icon_font
                    font.pixelSize: 16
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, form.width - 28)
                    text: parent.parent.text
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    color: tint
                    font.family: Config.options.font
                    font.pixelSize: 14
                }
            }
        }

        Message {
            visible: Auth.capsLock && !Auth.busy
            icon: "󰘲"
            text: "Caps Lock is on"
        }

        Message {
            visible: Auth.message !== ""
            text: Auth.message
            tint: Config.colors.error
        }
    }
}
