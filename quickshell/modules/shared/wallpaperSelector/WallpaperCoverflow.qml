pragma ComponentBehavior: Bound

import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Effects
import Qt5Compat.GraphicalEffects as GE
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

/**
 * Fullscreen coverflow wallpaper selector — alternative to the grid WallpaperSelector.
 * Activated when Config wallpaperSelector.style === "coverflow", or directly via IPC.
 *
 * Full-featured: supports selectionTarget (main, backdrop, a family's own and its backdrop),
 * multi-monitor, dark mode toggle, folder navigation, search, and runtime switch to grid.
 */
Scope {
    id: root

    // ─── Monitor resolution ───
    readonly property var focusedScreen: GlobalStates.focusedScreen
    readonly property var defaultScreen: focusedScreen ?? GlobalStates.primaryScreen

    readonly property var targetScreen: {
        const targetMon = Config.options?.wallpaperSelector?.targetMonitor ?? ""
        if (targetMon && targetMon.length > 0) {
            const s = Quickshell.screens.find(scr => scr.name === targetMon)
            if (s) return s
        }
        return root.defaultScreen
    }

    // ─── View mode: skew-only wallpaper picker ───
    readonly property string _viewMode: "skew"

    // ─── Selected monitor (for per-monitor wallpaper) ───
    readonly property bool multiMonitorActive: Config.options?.background?.multiMonitor?.enable ?? false
    property string _lockedTarget: ""
    property string _capturedMonitor: ""
    readonly property string selectedMonitor: {
        if (!multiMonitorActive) return ""
        if (_lockedTarget && _lockedTarget.length > 0) return _lockedTarget
        return _capturedMonitor ?? ""
    }
    readonly property string currentSelectionTarget: Wallpapers.currentSelectionTarget()
    readonly property string currentSelectionPath: Wallpapers.currentWallpaperPathForTarget(currentSelectionTarget, selectedMonitor)

    function captureSelectedMonitor() {
        if (!multiMonitorActive) {
            _lockedTarget = ""
            _capturedMonitor = ""
            return
        }

        const gsTarget = GlobalStates.wallpaperSelectorTargetMonitor ?? ""
        if (gsTarget && gsTarget.length > 0) {
            _lockedTarget = gsTarget
            _capturedMonitor = ""
            return
        }

        const configTarget = Config.options?.wallpaperSelector?.targetMonitor ?? ""
        if (configTarget && configTarget.length > 0) {
            _lockedTarget = configTarget
            _capturedMonitor = ""
            return
        }

        const screenTarget = root.targetScreen?.name ?? ""
        if (screenTarget && screenTarget.length > 0) {
            _lockedTarget = screenTarget
            _capturedMonitor = ""
            return
        }

        _lockedTarget = ""
        _capturedMonitor = CompositorService.isNiri ? (NiriService.currentOutput ?? "") : ""
    }

    // ─── Selection logic (mirrors WallpaperSelectorContent.selectWallpaperPath) ───
    function selectWallpaperPath(filePath, useDarkMode) {
        if (!filePath || filePath.length === 0) return

        const normalizedPath = FileUtils.trimFileProtocol(String(filePath))
        Wallpapers.applySelectionTarget(normalizedPath, root.currentSelectionTarget, useDarkMode, root.selectedMonitor)

        Config.setNestedValue("wallpaperSelector.selectionTarget", "main")
        Config.setNestedValue("wallpaperSelector.targetMonitor", "")
        GlobalStates.wallpaperSelectionTarget = "main"
        GlobalStates.wallpaperSelectorTargetMonitor = ""
        GlobalStates.coverflowSelectorOpen = false
    }

    // ─── Switch to grid mode ───
    function switchToGrid() {
        GlobalStates.coverflowSelectorOpen = false
        // Small delay so the coverflow panel closes before grid opens
        switchTimer.start()
    }

    Timer {
        id: switchTimer
        interval: 80
        repeat: false
        onTriggered: {
            Config.setNestedValue("wallpaperSelector.style", "grid")
            GlobalStates.wallpaperSelectorOpen = true
        }
    }

    // ─── Exit animation state ───
    property bool _closing: false

    Connections {
        target: GlobalStates
        function onCoverflowSelectorOpenChanged() {
            if (!GlobalStates.coverflowSelectorOpen && coverflowLoader.item) {
                // Start close animation
                root._closing = true
                coverflowLoader.item._entryReady = false
                coverflowLoader.item._contentReady = false
                _closeTimer.start()
            }
        }
    }

    Timer {
        id: _closeTimer
        interval: Appearance.calcEffectiveDuration(450)
        repeat: false
        onTriggered: root._closing = false
    }

    // ─── Panel ───
    Loader {
        id: coverflowLoader
        active: GlobalStates.coverflowSelectorOpen || root._closing

        sourceComponent: PanelWindow {
            id: panelWindow
            screen: root.targetScreen

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:coverflowSelector"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root._closing ? WlrKeyboardFocus.None : WlrKeyboardFocus.OnDemand
            color: "transparent"

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            // ─── Staggered entry state ───
            property bool _entryReady: false
            property bool _contentReady: false

            Timer {
                id: contentEntryTimer
                interval: Appearance.calcEffectiveDuration(80)
                repeat: false
                onTriggered: panelWindow._contentReady = true
            }

            Component.onCompleted: {
                root.captureSelectedMonitor()

                // Auto-detect selection target based on active family
                // (mirrors WallpaperSelector.qml's family-aware target logic)
                const explicitTarget = Config.options?.wallpaperSelector?.selectionTarget ?? "main"
                if (explicitTarget === "main" && Wallpapers.familyTarget() !== "main")
                    Config.setNestedValue("wallpaperSelector.selectionTarget", Wallpapers.familyTarget())

                // Sync directory to current wallpaper's folder on open
                // (The Connections handler below can't catch the initial signal
                //  because the Loader creates us AFTER coverflowSelectorOpen changed)
                const wp = root.currentSelectionPath
                const wpDir = FileUtils.parentDirectory(FileUtils.trimFileProtocol(String(wp)))
                const currentDir = Wallpapers.effectiveDirectory
                if (wpDir && wpDir.length > 0 && currentDir !== wpDir)
                    Wallpapers.setDirectory(wpDir)
                Wallpapers.searchQuery = ""
                // Update thumbnails on the active view
                const activeView = viewLoader.item
                if (activeView && typeof activeView.updateThumbnails === "function")
                    activeView.updateThumbnails()

                if (Appearance.animationsEnabled) {
                    // Kick off staggered entry: scrim first, content after delay
                    Qt.callLater(() => { panelWindow._entryReady = true })
                    contentEntryTimer.start()
                } else {
                    panelWindow._entryReady = true
                    panelWindow._contentReady = true
                }
            }

            // Each view paints its own full-screen preview of the focused wallpaper
            // ─── Skew View (parallelogram cards) ───
            Loader {
                id: viewLoader
                anchors.fill: parent
                focus: true
                sourceComponent: skewViewComponent
            }

            Component {
                id: skewViewComponent
                WallpaperSkewView {
                    id: skewContent
                    focus: true
                    folderModel: Wallpapers.folderModel
                    currentWallpaperPath: root.currentSelectionPath

                    // SkewView manages its own staggered enter/exit internally
                    // via _contentVisible. We only feed it the parent's ready signal
                    // so it knows when to reverse (close animation).
                    contentReady: panelWindow._contentReady

                    onWallpaperSelected: filePath => {
                        root.selectWallpaperPath(filePath, skewContent.useDarkMode)
                    }
                    onDirectorySelected: dirPath => {
                        Wallpapers.setDirectory(dirPath)
                    }
                    onCloseRequested: {
                        GlobalStates.coverflowSelectorOpen = false
                    }
                    onSwitchToGridRequested: {}
                    onSwitchToGalleryRequested: {}

                    Component.onCompleted: updateThumbnails()
                }
            }

            // Sync directory on re-open (Loader stays active if not destroyed)
            // Primary sync happens in Component.onCompleted above
            Connections {
                target: GlobalStates
                function onCoverflowSelectorOpenChanged() {
                    if (GlobalStates.coverflowSelectorOpen && panelWindow._contentReady) {
                        root.captureSelectedMonitor()
                        const wp = root.currentSelectionPath
                        const wpDir = FileUtils.parentDirectory(FileUtils.trimFileProtocol(String(wp)))
                        const currentDir = Wallpapers.effectiveDirectory
                        if (wpDir && wpDir.length > 0 && currentDir !== wpDir)
                            Wallpapers.setDirectory(wpDir)
                        Wallpapers.searchQuery = ""
                        // Update thumbnails on the active view
                        const activeView = viewLoader.item
                        if (activeView && typeof activeView.updateThumbnails === "function")
                            activeView.updateThumbnails()
                    } else if (!GlobalStates.coverflowSelectorOpen) {
                        root._lockedTarget = ""
                        root._capturedMonitor = ""
                    }
                }
            }

        }
    }

}
