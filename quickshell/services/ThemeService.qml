pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("../scripts/entropy-theme")
    readonly property bool applyTargets: Config.options?.appearance?.applyTargets ?? false
    property bool busy: false
    property string lastError: ""

    Process {
        id: themeRunner
        property string _stderr: ""
        stderr: SplitParser { onRead: line => themeRunner._stderr += line + "\n" }
        onExited: code => {
            root.busy = false
            if (code !== 0) {
                root.lastError = themeRunner._stderr.trim()
                console.warn("[ThemeService] entropy-theme failed:", root.lastError)
            } else {
                root.lastError = ""
            }
            themeRunner._stderr = ""
        }
    }

    function applyCurrent(): void {
        if (!Config.ready) return
        const matchWall = Config.options?.appearance?.matchWallpaper ?? false
        const wall = Config.options?.wallpaper?.current ?? ""
        const preset = Config.options?.appearance?.preset ?? "gruvbox-dark"
        const dark = Config.options?.appearance?.darkMode ?? true

        const args = [root.scriptPath]
        if (matchWall && wall.length > 0) {
            args.push("--wallpaper", wall)
            if (!dark) args.push("--light")
        } else {
            args.push("--preset", preset)
        }
        if (root.applyTargets) args.push("--apply")

        root.busy = true
        themeRunner.exec(args)
    }

    function setPreset(presetId: string): void {
        Config.setValue("appearance.matchWallpaper", false)
        Config.setValue("appearance.preset", presetId)
        applyCurrent()
    }

    function setMatchWallpaper(enabled: bool): void {
        Config.setValue("appearance.matchWallpaper", enabled)
        applyCurrent()
    }

    function setDarkMode(dark: bool): void {
        Config.setValue("appearance.darkMode", dark)
        applyCurrent()
    }
}
