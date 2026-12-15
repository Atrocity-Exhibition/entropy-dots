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

    function showOsd(kind: string): void {
        osdKind = kind
        osdOpen = true
        osdHideTimer.restart()
    }

    Timer {
        id: osdHideTimer
        interval: 1600
        onTriggered: root.osdOpen = false
    }

    function toggleOrbit(): void {
        if (overviewOpen && overviewMode === "orbit") {
            overviewOpen = false
        } else {
            overviewMode = "orbit"
            overviewOpen = true
        }
    }

    function toggleOverview(): void {
        if (overviewOpen && overviewMode === "overview") {
            overviewOpen = false
        } else {
            overviewMode = "overview"
            overviewOpen = true
        }
    }
}
