pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string themesPath: Config.repoRoot + "/defaults/themes.json"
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
    readonly property bool darkMode: Config.options?.appearance?.darkMode ?? true
    readonly property string wantedVariant: darkMode ? "dark" : "light"

    readonly property var activeTheme: {
        if (root.matchWallpaper && root.generatedPalette?.source === "wallpaper"
                && root.generatedPalette?.variant === root.wantedVariant)
            return root.generatedPalette
        if (!root.matchWallpaper && root.generatedPalette?.id === root.presetId
                && root.generatedPalette?.variant === root.wantedVariant)
            return root.generatedPalette
        const base = root.themes[root.presetId] ?? null
        if (base && base.variant === root.wantedVariant)
            return base
        return root.generatedPalette ?? base
    }

    readonly property bool lowPower: Config.options?.appearance?.lowPower ?? false
    readonly property bool animationsEnabled: !lowPower && (Config.options?.appearance?.animations ?? true)
    readonly property real animationSpeed: Math.max(0.25, Config.options?.appearance?.animationSpeed ?? 1.0)
    readonly property bool blurEnabled: !lowPower && (Config.options?.appearance?.blur ?? true)
    readonly property real surfaceOpacity: (Config.options?.appearance?.transparency ?? false)
        ? Math.max(0.4, Math.min(1.0, Config.options?.appearance?.backgroundOpacity ?? 0.92))
        : 1.0
    readonly property real scrimOpacity: Math.max(0, Math.min(0.85, (Config.options?.appearance?.scrimDim ?? 35) / 100.0))
    readonly property real uiScale: Math.max(0.75, Math.min(1.5, Config.options?.appearance?.uiScale ?? 1.0))
    readonly property real roundingScale: Math.max(0, Math.min(2.0, Config.options?.appearance?.roundingScale ?? 1.0))
    readonly property string fontFamily: Config.options?.appearance?.fontFamily ?? "Google Sans Flex"

    function animDuration(baseMs: int): int {
        return root.animationsEnabled ? Math.round(baseMs / root.animationSpeed) : 0
    }

    function _mix(c1: color, c2: color, weight1: real): color {
        const w = Math.max(0, Math.min(1, weight1))
        return Qt.rgba(c1.r * w + c2.r * (1 - w), c1.g * w + c2.g * (1 - w), c1.b * w + c2.b * (1 - w), c1.a * w + c2.a * (1 - w))
    }

    function _tonalBg(accent: color, isDark: bool): color {
        return _mix(colors.colLayer0, accent, isDark ? 0.70 : 0.78)
    }

    function _contrastInk(bg: color): color {
        const lum = 0.2126 * bg.r + 0.7152 * bg.g + 0.0722 * bg.b
        return lum > 0.45 ? "#14161a" : "#f7f8fc"
    }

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
        readonly property color colTertiary: ui?.tertiary ?? root._mix(colPrimary, colSecondary, 0.45)
        readonly property color colLayer0Border: ui?.border ?? (root.darkMode ? "#2d3039" : "#d4d6e0")

        readonly property color colOnPrimary: root._contrastInk(colPrimary)
        readonly property color colPrimaryContainer: root._mix(colPrimary, colLayer0, root.darkMode ? 0.34 : 0.24)
        readonly property color colOnPrimaryContainer: root._mix(colPrimary, colOnLayer0, 0.28)
        readonly property color colSecondaryContainer: root._mix(colSecondary, colLayer0, root.darkMode ? 0.32 : 0.22)
        readonly property color colOnSecondaryContainer: root._mix(colSecondary, colOnLayer0, 0.24)
        readonly property color colSurfaceContainerLow: root.darkMode ? root._mix(colLayer0, colLayer1, 0.45) : colLayer1
        readonly property color colSurfaceContainerHigh: root.darkMode ? colLayer1 : root._mix(colLayer0, "#ffffff", 0.35)
        readonly property color colSurfaceContainerHighest: colLayer2
        readonly property color colSurfaceBright: root._mix(colLayer2, colOnLayer0, 0.90)
        readonly property color colOnSurface: colOnLayer0
        readonly property color colOnSurfaceVariant: colSubtext
        readonly property color colOutline: colSubtext
        readonly property color colOutlineVariant: colLayer0Border
    }

    readonly property var rounding: QtObject {
        readonly property int unsharpen: Math.round(4 * root.roundingScale)
        readonly property int verysmall: Math.round(4 * root.roundingScale)
        readonly property int small: Math.round(8 * root.roundingScale)
        readonly property int normal: Math.round(12 * root.roundingScale)
        readonly property int large: Math.round(18 * root.roundingScale)
        readonly property int full: 9999
    }
}
