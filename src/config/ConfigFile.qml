// SPDX-License-Identifier: GPL-3.0-or-later
// One settings file, read again whenever it is saved. Its schema
// (src/schema) says what can be in it.

import QtQuick
import Quickshell
import Quickshell.Io
import "toml.js" as TomlLibrary
import "check.js" as Check

QtObject {
    id: root

    required property string name
    property string path: schema.file
    property var values: Check.defaults(schema)
    // every mistake as "lock.toml, line 3: ..."
    property list<string> problems: []
    // it has been read, or it isn't there
    property bool loaded: false

    readonly property var schema: Check.resolved(JSON.parse(schemaFile.text()))

    readonly property FileView schemaFile: FileView {
        path: Quickshell.shellPath(`schema/${root.name}.json`)
        blockLoading: true
    }

    readonly property FileView file: FileView {
        path: root.path
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.parse(text())
        onLoadFailed: root.parse("")
    }

    // A file that isn't valid TOML changes nothing until it is fixed.
    function parse(text) {
        let found;
        try {
            const result = Check.read(schema, TomlLibrary.Toml.parse(text), text);
            values = result.values;
            found = result.problems;
        } catch (e) {
            const reason = e.message.split("\n")[0].replace("Invalid TOML document: ", "");
            found = [{ line: e.line ?? 0, message: `can't be read: ${reason}` }];
        }
        problems = found.map(p => `${name}.toml${p.line ? ", line " + p.line : ""}: ${p.message}`);
        loaded = true;
    }
}
