pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
    id: root

    readonly property string homeDir: Quickshell.env("HOME") || ""
    readonly property string defaultFolder: homeDir + "/Pictures/Wallpapers"
    readonly property string folder: {
        const cfg = Config.options?.wallpaper?.folder ?? ""
        return cfg.length > 0 ? cfg : defaultFolder
    }
    readonly property string currentWallpaper: Config.options?.wallpaper?.current ?? ""
    readonly property alias model: folderModel

    signal wallpaperApplied(string path)

    FolderListModel {
        id: folderModel
        folder: Qt.resolvedUrl("file://" + root.folder)
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif"]
        showDirs: true
        showDotAndDotDot: false
        showDirsFirst: true
        sortField: FolderListModel.Time
    }

    Process {
        id: awwwExec
        onExited: code => {
            if (code !== 0)
                console.warn("[Wallpapers] awww img exited with", code)
        }
    }

    function _renderWithAwww(path: string, instant: bool): void {
        const tType = instant ? "none" : (Config.options?.wallpaper?.transitionType ?? "grow")
        const tSec = ((Config.options?.wallpaper?.transitionDurationMs ?? 600) / 1000.0).toFixed(2)
        awwwExec.exec(["awww", "img", path, "--transition-type", tType, "--transition-duration", tSec])
        // Mirror onto backdrop namespace so niri overview matches the active wallpaper.
        Quickshell.execDetached(["awww", "img", "-n", "backdrop", path, "--transition-type", tType, "--transition-duration", tSec])
    }

    function restore(): void {
        if (root.currentWallpaper.length > 0)
            _renderWithAwww(root.currentWallpaper, true)
    }

    function apply(path: string): void {
        if (!path || path.length === 0) return
        const clean = path.startsWith("file://") ? path.slice(7) : path
        Config.setValue("wallpaper.current", clean)
        _renderWithAwww(clean, false)
        root.wallpaperApplied(clean)
        if (Config.options?.appearance?.matchWallpaper ?? false)
            ThemeService.applyCurrent()
    }

    function setFolder(path: string): void {
        const clean = path.startsWith("file://") ? path.slice(7) : path
        Config.setValue("wallpaper.folder", clean)
    }

    function navigateUp(): void {
        const clean = root.folder.replace(/\/+$/, "")
        const idx = clean.lastIndexOf("/")
        setFolder(idx > 0 ? clean.slice(0, idx) : "/")
    }

    function random(): void {
        const imgs = []
        for (let i = 0; i < folderModel.count; ++i) {
            if (!(folderModel.get(i, "fileIsDir") ?? false))
                imgs.push(folderModel.get(i, "filePath"))
        }
        if (imgs.length === 0) return
        const pick = imgs[Math.floor(Math.random() * imgs.length)]
        if (pick) apply(String(pick))
    }
}
