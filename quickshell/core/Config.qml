pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/entropy-dots"
    readonly property string configPath: configDir + "/config.json"
    readonly property string repoHintPath: configDir + "/repo_path"

    FileView {
        id: repoHintFile
        path: root.repoHintPath
        blockLoading: true
        printErrors: false
    }

    // Works both via `qs -p <repo>/quickshell` and symlinked `qs -c entropy-dots`
    readonly property string repoRoot: {
        const envRepo = Quickshell.env("ENTROPY_REPO") ?? ""
        if (envRepo.length > 0) return envRepo
        // Calling .text() with blockLoading avoids the un-preloaded `loaded === false` trap.
        const hinted = repoHintFile.text().trim()
        if (hinted.length > 0) return hinted
        return Quickshell.shellPath("..")
    }
    readonly property string defaultsPath: repoRoot + "/defaults/config.json"

    property bool ready: false
    property var defaults: ({})
    property var options: ({})
    property string _lastSavedJson: ""

    signal configChanged()

    FileView {
        id: defaultConfig
        path: root.defaultsPath
        printErrors: false
        onLoaded: {
            try {
                root.defaults = JSON.parse(defaultConfig.text())
            } catch (e) {
                console.warn("[Config] invalid defaults/config.json:", e)
            }
            userConfig.reload()
        }
        onLoadFailed: userConfig.reload()
    }

    FileView {
        id: userConfig
        path: root.configPath
        watchChanges: true
        printErrors: false
        onLoaded: root._applyUserText(userConfig.text())
        onLoadFailed: {
            root.options = root._deepMerge(root.defaults, {})
            root.ready = true
            root.configChanged()
        }
        onFileChanged: userConfig.reload()
    }

    function _isObj(v): bool {
        return v !== null && typeof v === "object" && !Array.isArray(v)
    }

    function _deepMerge(base, over): var {
        const out = Array.isArray(base) ? base.slice() : Object.assign({}, base)
        if (!_isObj(over)) return out
        for (const k of Object.keys(over)) {
            if (_isObj(over[k]) && _isObj(out[k]))
                out[k] = _deepMerge(out[k], over[k])
            else
                out[k] = over[k]
        }
        return out
    }

    function _applyUserText(raw: string): void {
        if (!raw || raw.trim().length === 0) {
            root.options = root._deepMerge(root.defaults, {})
        } else {
            if (raw.trim() === root._lastSavedJson.trim() && root.ready)
                return
            try {
                const parsed = JSON.parse(raw)
                root.options = root._deepMerge(root.defaults, parsed)
            } catch (e) {
                console.warn("[Config] invalid user config.json:", e)
                root.options = root._deepMerge(root.defaults, {})
            }
        }
        root.ready = true
        root.configChanged()
    }

    Timer {
        id: writeTimer
        interval: 180
        onTriggered: {
            const text = JSON.stringify(root.options, null, 2) + "\n"
            root._lastSavedJson = text.trim()
            Quickshell.execDetached(["mkdir", "-p", root.configDir])
            userConfig.setText(text)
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
        writeTimer.restart()
        root.configChanged()
    }

    function matchesScreen(filterValue, screenName: string): bool {
        if (!filterValue) return true
        const list = Array.isArray(filterValue)
            ? filterValue.map(s => String(s).trim()).filter(Boolean)
            : String(filterValue).split(",").map(s => s.trim()).filter(Boolean)
        return list.length === 0 || list.includes(screenName)
    }
}
