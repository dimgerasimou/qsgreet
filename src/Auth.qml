// SPDX-License-Identifier: GPL-3.0-or-later
// The login itself: user/session choice, greetd conversation, remembering.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

Singleton {
    id: root

    property int userIndex: 0
    property int sessionIndex: 0
    readonly property var user: Users.list[userIndex] ?? null
    readonly property var session: Sessions.list[sessionIndex] ?? null

    // the typed password, shared by every form (mirror layout)
    property string input: ""
    property string message: ""
    property bool busy: false
    // true from a successful login until the session starts: the windows
    // fade out meanwhile, so the handoff isn't a hard cut to black
    property bool leaving: false
    // Caps Lock, as far as the typed keys tell (see LoginForm). Starts
    // off: the greeter's compositor starts with a fresh keyboard state.
    property bool capsLock: false
    // false when run outside greetd (preview from your own session)
    readonly property bool available: Greetd.available

    signal failed()

    property string _password: ""
    property string _savedUser: ""
    property string _savedSession: ""

    function nextUser(step) {
        if (Users.list.length > 0)
            userIndex = (userIndex + step + Users.list.length) % Users.list.length;
    }

    function nextSession(step) {
        if (Sessions.list.length > 0)
            sessionIndex = (sessionIndex + step + Sessions.list.length) % Sessions.list.length;
    }

    function login(password) {
        if (busy || !user || !session)
            return;
        if (!available) {
            message = "Preview: greetd isn't running";
            return;
        }
        busy = true;
        message = "";
        _password = password;
        Greetd.createSession(user.login);
    }

    function _fail(text) {
        busy = false;
        _password = "";
        input = "";
        message = text;
        failed();
    }

    function _launch() {
        state.setText(user.login + "\t" + session.name + "\n");
        // greetd joins these words with spaces and runs
        // `sh -c "exec <words>"` (after sourcing /etc/profile), so pass the
        // Exec line's words as they are: wrapping them in another
        // `sh -c "..."` loses the quoting and the session exits at once.
        const cmd = session.exec.split(/\s+/).filter(a => a.length > 0);
        // keep the session's console output off the screen (Hyprland
        // writes its own log anyway)
        if (Config.quietSession)
            cmd.push(">/dev/null", "2>&1");
        Greetd.launch(cmd, ["XDG_SESSION_TYPE=wayland"]);
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) {
                if (root._password === "") {
                    // a second prompt (e.g. password expired): not handled here
                    Greetd.cancelSession();
                    root._fail(message);
                    return;
                }
                Greetd.respond(root._password);
                root._password = "";
            } else if (error) {
                root.message = message;
            }
        }

        function onAuthFailure(message) {
            root._fail("Wrong password");
        }

        function onReadyToLaunch() {
            root.leaving = true;
            launchDelay.start();
        }

        function onError(error) {
            Greetd.cancelSession();
            root._fail(error);
        }
    }

    // a little longer than the windows' fade (GreeterWindow, 250 ms)
    Timer {
        id: launchDelay
        interval: 300
        onTriggered: root._launch()
    }

    // last user + session: "login<TAB>session name"
    FileView {
        id: state
        path: Config.stateFile
        blockLoading: true
        printErrors: false
    }

    function _restore() {
        const ui = Users.list.findIndex(u => u.login === _savedUser);
        if (ui >= 0) userIndex = ui;
        const si = Sessions.list.findIndex(s => s.name === _savedSession);
        if (si >= 0) sessionIndex = si;
    }

    Component.onCompleted: {
        const p = (state.text() || "").trim().split("\t");
        _savedUser = p[0] ?? "";
        _savedSession = p[1] ?? "";
        _restore();
    }

    Connections {
        target: Users
        function onListChanged() { root._restore(); }
    }

    Connections {
        target: Sessions
        function onListChanged() { root._restore(); }
    }
}
