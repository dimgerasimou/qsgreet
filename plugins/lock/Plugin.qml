// SPDX-License-Identifier: GPL-3.0-or-later
// The page for the lock screen in `hem settings` (options.json, which is
// qsgreet's src/schema/lock.json), and a button for the quick settings.

import Quickshell
import qs.plugins

Plugin {
    api: 1
    quick: ({ lock: { icon: "lock", title: "Lock", description: "Locks the screen.",
        run: () => Quickshell.execDetached(["qsgreet", "lock"]) } })
}
