pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string themesPath: Quickshell.shellPath("../defaults/themes.json")
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/entropy-dots/theme"
    readonly property string generatedPalettePath: stateDir + "/palette.json"

    property var themes: ({})
    property var generatedPalette: null

    FileView {
        id: themesFile
        path: root.themesPath
        printErrors: false
        onLoaded: {
            try {
                root.themes = JSON.parse(themesFile.text())?.themes ?? {}
            } catch (e) {
                console.warn("[Appearance] invalid themes.json:", e)
            }
        }
    }

    FileView {
        id: generatedFile
        path: root.generatedPalettePath
        watchChanges: true
        printErrors: false
        onLoaded: root._loadGenerated()
        onFileChanged: generatedFile.reload()
    }

    function _loadGenerated(): void {
        try {
            const parsed = JSON.parse(generatedFile.text())
            if (parsed && parsed.ui) root.generatedPalette = parsed
        } catch (e) {
            console.warn("[Appearance] invalid generated palette:", e)
        }
    }

    readonly property bool matchWallpaper: Config.options?.appearance?.matchWallpaper ?? false
    readonly property string presetId: Config.options?.appearance?.preset ?? "gruvbox-dark"
    readonly property var activeTheme: {
        if (root.matchWallpaper && root.generatedPalette?.source === "wallpaper")
            return root.generatedPalette
        return root.themes[root.presetId] ?? root.generatedPalette ?? null
    }
    readonly property bool darkMode: root.activeTheme
        ? root.activeTheme.variant === "dark"
        : (Config.options?.appearance?.darkMode ?? true)
    readonly property bool animationsEnabled: Config.options?.appearance?.animations ?? true

    readonly property var colors: QtObject {
        readonly property var ui: root.activeTheme?.ui ?? null
        readonly property color colLayer0: ui?.layer0 ?? (root.darkMode ? "#111318" : "#f9f9ff")
        readonly property color colLayer1: ui?.layer1 ?? (root.darkMode ? "#1a1c22" : "#efeff7")
        readonly property color colLayer2: ui?.layer2 ?? (root.darkMode ? "#252830" : "#e3e4ee")
        readonly property color colOnLayer0: ui?.onLayer0 ?? (root.darkMode ? "#e2e2e9" : "#1a1b20")
        readonly property color colOnLayer1: ui?.onLayer1 ?? (root.darkMode ? "#e2e2e9" : "#1a1b20")
        readonly property color colSubtext: ui?.subtext ?? (root.darkMode ? "#9ea3b0" : "#5c5f6a")
        readonly property color colPrimary: ui?.primary ?? (root.darkMode ? "#a8c7fa" : "#2f5da8")
        readonly property color colSecondary: ui?.secondary ?? (root.darkMode ? "#c4b5fd" : "#6d28d9")
        readonly property color colLayer0Border: ui?.border ?? (root.darkMode ? "#2d3039" : "#d4d6e0")
    }

    readonly property var rounding: QtObject {
        readonly property int small: 8
        readonly property int normal: 12
        readonly property int large: 18
        readonly property int full: 9999
    }
}
