pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/entropy-dots"
    readonly property string configPath: configDir + "/config.json"
    readonly property string defaultsPath: Quickshell.shellPath("../defaults/config.json")

    property bool ready: false
    property var options: ({})

    signal configChanged()

    FileView {
        id: userConfig
        path: root.configPath
        watchChanges: true
        printErrors: false
        onLoaded: root._applyText(userConfig.text())
        onLoadFailed: err => {
            // Fall back to repo defaults until a user config exists
            defaultConfig.reload()
        }
        onFileChanged: userConfig.reload()
    }

    FileView {
        id: defaultConfig
        path: root.defaultsPath
        printErrors: false
        onLoaded: {
            if (!root.ready) root._applyText(defaultConfig.text())
        }
    }

    function _applyText(raw: string): void {
        if (!raw || raw.trim().length === 0) return
        try {
            root.options = JSON.parse(raw)
            root.ready = true
            root.configChanged()
        } catch (e) {
            console.warn("[Config] invalid JSON:", e)
        }
    }

    function getValue(dottedKey: string, fallback: var): var {
        if (!dottedKey) return fallback
        const parts = dottedKey.split(".")
        let cur = root.options
        for (let i = 0; i < parts.length; ++i) {
            if (cur === null || cur === undefined || typeof cur !== "object")
                return fallback
            cur = cur[parts[i]]
        }
        return cur === undefined ? fallback : cur
    }

    function setValue(dottedKey: string, value: var): void {
        const parts = dottedKey.split(".")
        const next = JSON.parse(JSON.stringify(root.options ?? {}))
        let cur = next
        for (let i = 0; i < parts.length - 1; ++i) {
            if (typeof cur[parts[i]] !== "object" || cur[parts[i]] === null)
                cur[parts[i]] = {}
            cur = cur[parts[i]]
        }
        cur[parts[parts.length - 1]] = value
        root.options = next
        userConfig.setText(JSON.stringify(next, null, 2) + "\n")
        root.configChanged()
    }
}
