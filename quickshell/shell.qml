//@ pragma UseQApplication
//@ pragma NativeTextRendering
//@ pragma ShellId entropy-dots
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.services
import qs.background
import qs.overlays
import qs.dock
import qs.sidebars.ii
import qs.dashboard
import qs.overview
import qs.widgets

ShellRoot {
    id: root

    readonly property var _config: Config
    readonly property var _states: GlobalStates
    readonly property var _niri: NiriService
    readonly property var _audio: Audio
    readonly property var _notifications: Notifications
    readonly property var _wallpapers: Wallpapers
    readonly property var _theme: ThemeService
    readonly property var _mpris: MprisService
    readonly property var _battery: Battery
    readonly property var _idle: IdleService

    readonly property string barStyle: Config.options?.bar?.style ?? "classic"

    Binding {
        target: Quickshell
        property: "watchFiles"
        value: !GlobalStates.lockOpen
    }

    function _onReadyBoot(): void {
        ThemeService.applyCurrent()
        Wallpapers.restore()
    }

    Connections {
        target: Config
        function onReadyChanged(): void {
            if (Config.ready) root._onReadyBoot()
        }
    }

    Component.onCompleted: {
        if (Config.ready) root._onReadyBoot()
    }

    // Core surfaces
    Background {}
    Osd {}
    NotificationPopups {}
    LockScreen {}
    PolkitDialog {}
    SessionScreen {}
    CloseConfirm { id: closeConfirm }

    // Bars & primary shell
    LazyLoader {
        active: Config.ready && (root.barStyle === "classic" || root.barStyle === "island")
        source: "bars/ii/IiBar.qml"
    }
    LazyLoader {
        active: Config.ready && root.barStyle === "pill"
        source: "bars/pill/PillBar.qml"
    }
    LazyLoader {
        active: Config.ready && (root.barStyle === "iris" || root.barStyle === "notch")
        source: "bars/iris/IrisBar.qml"
    }
    Dock {}
    SidebarLeft {}
    SidebarRight {}
    Dashboard {}
    LazyLoader {
        active: Config.ready && (Config.options?.workspaceStrip?.enable ?? false)
        source: "workspace-strip/WorkspaceStrip.qml"
    }

    // Overview/Orbit, skew wallpaper switcher, widgets & overlays
    Overview {}
    DesktopWidgets {}
    LazyLoader {
        active: Config.ready && GlobalStates.wallpaperSwitcherOpen
        source: "wallpaper-switcher/WallpaperSwitcher.qml"
    }
    ClipboardPanel {}
    RegionSelector { id: regionSelector }
    Cheatsheet {}
    MediaControls {}
    AltSwitcher { id: altSwitcher }
    ToolsOverlay {}

    IpcHandler {
        target: "bar"
        function toggle(): void { GlobalStates.barOpen = !GlobalStates.barOpen }
        function open(): void { GlobalStates.barOpen = true }
        function close(): void { GlobalStates.barOpen = false }
        function style(name: string): void { Config.setValue("bar.style", name) }
    }

    IpcHandler {
        target: "orbit"
        function toggle(): void { GlobalStates.toggleOrbit() }
        function open(): void { GlobalStates.overviewMode = "orbit"; GlobalStates.overviewOpen = true }
        function close(): void { if (GlobalStates.overviewMode === "orbit") GlobalStates.overviewOpen = false }
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { GlobalStates.toggleOverview() }
        function open(): void { GlobalStates.overviewMode = "overview"; GlobalStates.overviewOpen = true }
        function close(): void { GlobalStates.overviewOpen = false }
    }

    IpcHandler {
        target: "wallpaperSwitcher"
        function toggle(): void { GlobalStates.wallpaperSwitcherOpen = !GlobalStates.wallpaperSwitcherOpen }
        function open(): void { GlobalStates.wallpaperSwitcherOpen = true }
        function close(): void { GlobalStates.wallpaperSwitcherOpen = false }
    }

    IpcHandler {
        target: "wallpaper"
        function apply(path: string): void { Wallpapers.apply(path) }
        function setFolder(path: string): void { Wallpapers.setFolder(path) }
        function random(): void { Wallpapers.random() }
    }

    IpcHandler {
        target: "theme"
        function preset(id: string): void { ThemeService.setPreset(id) }
        function matchWallpaper(enabled: bool): void { ThemeService.setMatchWallpaper(enabled) }
        function toggleDark(): void { ThemeService.setDarkMode(!Appearance.darkMode) }
        function reload(): void { ThemeService.applyCurrent() }
    }

    IpcHandler {
        target: "audio"
        function volumeUp(): void { Audio.incrementVolume(); GlobalStates.showOsd("volume") }
        function volumeDown(): void { Audio.decrementVolume(); GlobalStates.showOsd("volume") }
        function mute(): void { Audio.toggleMute(); GlobalStates.showOsd("volume") }
        function micMute(): void { Audio.toggleMicMute(); GlobalStates.showOsd("mic") }
    }

    IpcHandler {
        target: "osd"
        function volume(): void { GlobalStates.showOsd("volume") }
        function mic(): void { GlobalStates.showOsd("mic") }
        function brightness(pct: real): void { GlobalStates.showBrightness(pct) }
    }

    IpcHandler {
        target: "notifications"
        function toggleDnd(): void { Notifications.silent = !Notifications.silent }
        function dismissAll(): void { Notifications.dismissAll() }
    }

    IpcHandler {
        target: "lock"
        function activate(): void { GlobalStates.lockOpen = true }
    }

    IpcHandler {
        target: "session"
        function toggle(): void { GlobalStates.sessionOpen = !GlobalStates.sessionOpen }
        function open(): void { GlobalStates.sessionOpen = true }
        function close(): void { GlobalStates.sessionOpen = false }
    }

    IpcHandler {
        target: "closeConfirm"
        function trigger(): void { closeConfirm.requestClose() }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { GlobalStates.clipboardOpen = !GlobalStates.clipboardOpen }
        function open(): void { GlobalStates.clipboardOpen = true }
        function close(): void { GlobalStates.clipboardOpen = false }
    }

    IpcHandler {
        target: "region"
        function menu(): void { GlobalStates.regionSelectorOpen = !GlobalStates.regionSelectorOpen }
        function area(): void { regionSelector.capture("area") }
        function full(): void { regionSelector.capture("full") }
        function ocr(): void { regionSelector.capture("ocr") }
        function color(): void { regionSelector.capture("color") }
    }

    IpcHandler {
        target: "cheatsheet"
        function toggle(): void { GlobalStates.cheatsheetOpen = !GlobalStates.cheatsheetOpen }
        function open(): void { GlobalStates.cheatsheetOpen = true }
        function close(): void { GlobalStates.cheatsheetOpen = false }
    }

    IpcHandler {
        target: "mediaControls"
        function toggle(): void { GlobalStates.mediaControlsOpen = !GlobalStates.mediaControlsOpen }
        function open(): void { GlobalStates.mediaControlsOpen = true }
        function close(): void { GlobalStates.mediaControlsOpen = false }
    }

    IpcHandler {
        target: "mpris"
        function playPause(): void { MprisService.togglePlaying() }
        function next(): void { MprisService.next() }
        function previous(): void { MprisService.previous() }
    }

    IpcHandler {
        target: "altSwitcher"
        function next(): void { altSwitcher.step(1) }
        function prev(): void { altSwitcher.step(-1) }
        function commit(): void { altSwitcher.commit() }
    }

    IpcHandler {
        target: "overlay"
        function toggle(): void { GlobalStates.overlayOpen = !GlobalStates.overlayOpen }
        function open(): void { GlobalStates.overlayOpen = true }
        function close(): void { GlobalStates.overlayOpen = false }
    }

    IpcHandler {
        target: "sidebarLeft"
        function toggle(): void { GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen }
        function open(): void { GlobalStates.sidebarLeftOpen = true }
        function close(): void { GlobalStates.sidebarLeftOpen = false }
    }

    IpcHandler {
        target: "sidebarRight"
        function toggle(): void { GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen }
        function open(): void { GlobalStates.sidebarRightOpen = true }
        function close(): void { GlobalStates.sidebarRightOpen = false }
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { GlobalStates.dashboardOpen = !GlobalStates.dashboardOpen }
        function open(): void { GlobalStates.dashboardOpen = true }
        function close(): void { GlobalStates.dashboardOpen = false }
    }

    IpcHandler {
        target: "settings"
        function open(): void { Quickshell.execDetached(["entropy", "settings"]) }
        function toggle(): void { Quickshell.execDetached(["entropy", "settings"]) }
        function openPage(key: string): void { Quickshell.execDetached(["entropy", "settings", key]) }
    }
}
