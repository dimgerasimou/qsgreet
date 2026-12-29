// SPDX-License-Identifier: GPL-3.0-or-later
// The session dropdown. "compact" is a chip as wide as its text, for the
// styles that keep it away from the login form.

import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: combo

    required property LoginForm form
    // the item that fills the window: the list stays inside it, and a press
    // anywhere on it closes the list
    required property Item area
    property var colors: Config.colors
    property bool compact: false

    readonly property bool canOpen: form.interactive && Sessions.list.length > 1

    // the lock screen has no sessions to pick
    visible: !Config.locker
    implicitWidth: row.implicitWidth + 30
    implicitHeight: compact ? 40 : 48
    radius: compact ? height / 2 : 14
    color: comboMouse.containsMouse ? Qt.alpha(colors.surface, 0.8) : colors.box
    border.width: 1
    border.color: form.sessionsOpen ? colors.accent : Qt.alpha(colors.subtext, 0.25)

    Behavior on color { ColorAnimation { duration: 120 } }

    Frost { colors: combo.colors }

    // While the list is open, any press outside it (also on a button or the
    // password field) closes it. The press isn't used up: it still reaches
    // whatever is under it.
    MouseArea {
        parent: combo.area
        anchors.fill: parent
        z: 1000
        enabled: combo.form.sessionsOpen
        // a MouseArea shows the arrow by default, even when disabled, and
        // this one is on top of everything: without this no button or field
        // underneath could set its own cursor
        cursorShape: undefined
        onPressed: mouse => {
            mouse.accepted = false;
            const over = item => item.contains(mapToItem(item, mouse.x, mouse.y));
            if (!over(popup) && !over(combo))
                combo.form.sessionsOpen = false;
        }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 14
        spacing: 10

        Text {
            text: "󰍹"
            color: combo.colors.subtext
            font.family: Config.options.icon_font
            font.pixelSize: 18
        }

        Text {
            Layout.fillWidth: true
            text: Auth.session?.name ?? "No sessions"
            elide: Text.ElideRight
            color: combo.colors.text
            font.family: Config.options.font
            font.pixelSize: 16
        }

        Text {
            visible: combo.canOpen
            text: "󰅀"
            color: combo.colors.subtext
            font.family: Config.options.icon_font
            font.pixelSize: 18
            rotation: combo.form.sessionsOpen ? 180 : 0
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
            combo.form.sessionsOpen = !combo.form.sessionsOpen;
            combo.form.focusPassword();
        }
    }

    // the list, under the box (may hang below the card)
    Rectangle {
        id: popup
        visible: opacity > 0
        opacity: combo.form.sessionsOpen ? 1 : 0
        z: 10
        // below the box, or above it when the screen ends first. Decided on
        // opening, so it stays there while it fades out.
        property bool up: false
        y: up ? -height - 6 : combo.height + 6

        Connections {
            target: combo.form
            function onSessionsOpenChanged() {
                if (combo.form.sessionsOpen)
                    popup.up = combo.mapToItem(combo.area, 0, combo.height + 6 + popup.height).y > combo.area.height - 24;
            }
        }
        width: Math.max(combo.width, 220)
        height: list.contentHeight + 12
        radius: 14
        color: Qt.alpha(Config.colors.background, 0.97)
        border.width: 1
        border.color: Qt.alpha(Config.colors.accent, 0.6)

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
                radius: popup.radius - 6
                color: current ? Qt.alpha(Config.colors.accent, 0.25)
                     : itemMouse.containsMouse ? Qt.alpha(Config.colors.surface, 0.8)
                     : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.name
                    elide: Text.ElideRight
                    color: current ? Config.colors.accent : Config.colors.text
                    font.family: Config.options.font
                    font.pixelSize: 15
                }

                MouseArea {
                    id: itemMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Auth.sessionIndex = index;
                        combo.form.sessionsOpen = false;
                        combo.form.focusPassword();
                    }
                }
            }
        }
    }
}
