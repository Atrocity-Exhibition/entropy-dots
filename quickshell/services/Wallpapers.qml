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
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.mp4", "*.webm"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    Process {
        id: awwwExec
        onExited: code => {
            if (code !== 0)
                console.warn("[Wallpapers] awww img exited with", code)
        }
    }

    function apply(path: string): void {
        if (!path || path.length === 0) return
        const clean = path.startsWith("file://") ? path.slice(7) : path
        Config.setValue("wallpaper.current", clean)
        awwwExec.exec(["awww", "img", clean, "--transition-type", "grow", "--transition-duration", "0.6"])
        root.wallpaperApplied(clean)
        if (Config.options?.appearance?.matchWallpaper ?? false)
            ThemeService.applyCurrent()
    }

    function setFolder(path: string): void {
        const clean = path.startsWith("file://") ? path.slice(7) : path
        Config.setValue("wallpaper.folder", clean)
    }
}
