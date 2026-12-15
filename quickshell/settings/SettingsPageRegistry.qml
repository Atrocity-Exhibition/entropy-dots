pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    // Matches iNiR SettingsPageRegistry categories/icons/descriptions minus dropped families & bloat.
    readonly property var sections: [
        {
            label: "Essentials",
            pages: [
                { key: "home", name: "Home", icon: "home", desc: "What you change most", source: "pages/HomePage.qml" }
            ]
        },
        {
            label: "Appearance",
            pages: [
                { key: "themes", name: "Themes", icon: "palette", desc: "Colors, fonts, styles", source: "pages/ThemesPage.qml" },
                { key: "effects", name: "Effects", icon: "blur_on", desc: "Blur, glass, motion and rendering policy", source: "pages/EffectsPage.qml" },
                { key: "wallpapers", name: "Wallpaper", icon: "texture", desc: "Source, motion, screens, effects", source: "pages/WallpapersPage.qml" },
                { key: "widgets", name: "Widgets", icon: "widgets", desc: "Clock and desktop widgets", source: "pages/WidgetsPage.qml" }
            ]
        },
        {
            label: "Shell",
            pages: [
                { key: "bars", name: "Bar", icon: "toast", iconRotation: 180, desc: "Position, tray, modules", source: "pages/BarsPage.qml" },
                { key: "orbit", name: "Orbit", icon: "hub", desc: "Niri workspace navigator", source: "pages/OrbitPage.qml" },
                { key: "shell-layout", name: "Shell Layout", icon: "dashboard_customize", desc: "Persistent shell surfaces", source: "pages/ShellLayoutPage.qml" },
                { key: "panels", name: "Panels", icon: "bottom_app_bar", desc: "Dock, sidebars, overview, overlays", source: "pages/PanelsPage.qml" },
                { key: "dock", name: "Dock", icon: "call_to_action", desc: "Dock style, position, behavior and indicators", source: "pages/DockPage.qml" },
                { key: "sidebars", name: "Sidebars", icon: "side_navigation", desc: "Left and right sidebar content and behavior", source: "pages/SidebarsPage.qml" },
                { key: "dashboard", name: "Dashboard", icon: "space_dashboard", desc: "Welcome hub panel & widgets", source: "pages/DashboardPage.qml" },
                { key: "workspace-strip", name: "Workspace Strip", icon: "view_sidebar", desc: "Edge strip for workspace navigation", source: "pages/WorkspaceStripPage.qml" }
            ]
        },
        {
            label: "System",
            pages: [
                { key: "system", name: "System", icon: "browse", desc: "Audio, lock, close confirmation", source: "pages/SystemPage.qml" },
                { key: "services", name: "Services", icon: "settings", desc: "Notifications, idle & sleep timers", source: "pages/ServicesPage.qml" },
                { key: "tools", name: "Tools", icon: "build", desc: "Recording, screenshots, overlays", source: "pages/ToolsPage.qml" },
                { key: "compositor", name: "Compositor", icon: "desktop_windows", desc: "Display, input, layout", source: "pages/CompositorPage.qml" },
                { key: "advanced", name: "Advanced", icon: "construction", desc: "Color gen, targets", source: "pages/AdvancedPage.qml" },
                { key: "autostart", name: "Autostart", icon: "rocket_launch", desc: "Apps that start with Niri", source: "pages/AutostartPage.qml" }
            ]
        },
        {
            label: "Reference",
            pages: [
                { key: "shortcuts", name: "Shortcuts", icon: "keyboard", desc: "Keybindings reference & cheatsheet", source: "pages/ShortcutsPage.qml" },
                { key: "about", name: "About", icon: "info", desc: "Version & credits", source: "pages/AboutPage.qml" }
            ]
        }
    ]

    readonly property var aliases: ({
        "quick": "home",
        "bar": "bars",
        "wallpaper": "wallpapers",
        "edit": "shortcuts",
        "overlay": "shortcuts"
    })

    // Lightweight search entries so typing any topic jumps right to its page.
    readonly property var searchTopics: [
        { key: "home", label: "Dark mode & color source", section: "Home" },
        { key: "themes", label: "Gogh color presets (30 themes)", section: "Themes" },
        { key: "themes", label: "UI font family, scale & rounding", section: "Themes › Typography" },
        { key: "effects", label: "Blur, animations, scrim & low power", section: "Effects" },
        { key: "wallpapers", label: "Wallpaper folder & skew switcher", section: "Wallpaper" },
        { key: "wallpapers", label: "awww transition type & duration", section: "Wallpaper" },
        { key: "widgets", label: "Desktop clock widget", section: "Widgets" },
        { key: "bars", label: "Bar type: Classic, Island, Notch (iRiS), Pill", section: "Bar › Appearance" },
        { key: "bars", label: "Clock format, seconds & tray", section: "Bar › Behavior" },
        { key: "orbit", label: "Orbit stage mode & hot corner", section: "Orbit" },
        { key: "panels", label: "Overview, notifications, OSD & clipboard", section: "Panels" },
        { key: "dock", label: "Dock style, position, icon size & auto-hide", section: "Dock" },
        { key: "sidebars", label: "Left/right sidebar width & widgets", section: "Sidebars" },
        { key: "dashboard", label: "Dashboard greeting & power actions", section: "Dashboard" },
        { key: "workspace-strip", label: "Workspace strip edge & auto-hide", section: "Workspace Strip" },
        { key: "system", label: "Max volume, step & lock before sleep", section: "System" },
        { key: "system", label: "Close confirmation dialog", section: "System" },
        { key: "services", label: "Do Not Disturb & clear notifications", section: "Services" },
        { key: "services", label: "Caffeine, screen off, idle lock & suspend timers", section: "Services › Idle & Sleep" },
        { key: "tools", label: "Screen recording, screenshots, OCR & color picker", section: "Tools" },
        { key: "compositor", label: "Niri config.d files & reload", section: "Compositor" },
        { key: "advanced", label: "Foot, GTK, Neovim, Niri & Fastfetch color targets", section: "Advanced" },
        { key: "autostart", label: "50-startup.kdl launch entries", section: "Autostart" },
        { key: "shortcuts", label: "Keybindings (70-binds.kdl) & cheatsheet overlay", section: "Shortcuts" },
        { key: "about", label: "Active theme & Niri IPC status", section: "About" }
    ]

    function resolveKey(raw: string): string {
        const k = String(raw || "").trim().toLowerCase()
        return aliases[k] ?? k
    }
}
