// SPDX-License-Identifier: GPL-3.0-or-later
// Where an item is on the picture behind it, for shaders that show a part
// of that picture.

import QtQuick
import Quickshell

Item {
    id: root

    required property Item item
    property Item backdrop
    // x, y, width and height, 0 to 1
    readonly property rect place: {
        watcher.transform;
        if (!backdrop?.width || !backdrop.height)
            return Qt.rect(0, 0, 1, 1);
        const r = item.mapToItem(backdrop, 0, 0, item.width, item.height);
        return Qt.rect(r.x / backdrop.width, r.y / backdrop.height,
                       r.width / backdrop.width, r.height / backdrop.height);
    }

    visible: false

    TransformWatcher {
        id: watcher
        a: root.item
        b: root.backdrop
    }
}
