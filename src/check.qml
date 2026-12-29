// SPDX-License-Identifier: GPL-3.0-or-later
// `qsgreet check`: prints every mistake in the settings.

import QtQuick
import Quickshell
import qs.config

ShellRoot {
    id: root

    readonly property list<ConfigFile> files: [
        ConfigFile { name: "greeter"; path: Config.greeterPath },
        ConfigFile { name: "lock"; path: Config.lockPath },
        ConfigFile { name: "theme"; path: `${Config.themeFolder}/theme.toml` }
    ]
    readonly property bool loaded: Array.from(files).every(f => f.loaded)
    onLoadedChanged: tell()
    Component.onCompleted: tell()

    function tell() {
        if (!loaded)
            return;
        for (const file of files)
            file.problems.forEach(problem => console.log(problem));
        console.log("checked");
        Qt.quit();
    }
}
