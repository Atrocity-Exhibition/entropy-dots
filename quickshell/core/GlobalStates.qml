pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool barOpen: true
    property bool sidebarLeftOpen: false
    property bool sidebarRightOpen: false
    property bool dashboardOpen: false
    property bool overviewOpen: false
    property string overviewMode: "orbit"
    property bool wallpaperSwitcherOpen: false
    property bool settingsOpen: false
    property string settingsPageKey: "home"
    property bool overlayOpen: false
    property bool lockOpen: false
    property bool sessionOpen: false
    property bool closeConfirmOpen: false
    property bool clipboardOpen: false
    property bool regionSelectorOpen: false
    property bool cheatsheetOpen: false
    property bool mediaControlsOpen: false
    property bool altSwitcherOpen: false

    // Transient OSD state
    property bool osdOpen: false
    property string osdKind: "volume" // "volume" | "mic" | "brightness"
    property real osdBrightness: 1.0

    function showOsd(kind: string): void {
        if (!(Config.options?.panels?.osd ?? true)) return
        osdKind = kind
        osdOpen = true
        osdHideTimer.restart()
    }

    function showBrightness(fraction: real): void {
        osdBrightness = Math.max(0, Math.min(1, fraction))
        showOsd("brightness")
    }

    Timer {
        id: osdHideTimer
        interval: Config.options?.panels?.osdTimeoutMs ?? 1600
        onTriggered: root.osdOpen = false
    }

    function toggleOrbit(): void {
        if (!(Config.options?.orbit?.enable ?? true)) {
            toggleOverview()
            return
        }
        if (overviewOpen && overviewMode === "orbit") {
            overviewOpen = false
        } else {
            overviewMode = "orbit"
            overviewOpen = true
        }
    }

    function toggleOverview(): void {
        if (!(Config.options?.panels?.overview ?? true)) return
        if (overviewOpen && overviewMode === "overview") {
            overviewOpen = false
        } else {
            overviewMode = "overview"
            overviewOpen = true
        }
    }
}
