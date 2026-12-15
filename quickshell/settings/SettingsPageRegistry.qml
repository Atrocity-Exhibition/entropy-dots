pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var sections: [
        {
            label: "Appearance",
            pages: [
                { key: "home", name: "Home", icon: "home", desc: "Wallpaper, dark/light mode, active palette", source: "pages/HomePage.qml" },
                { key: "themes", name: "Themes", icon: "palette", desc: "30 Gogh color schemes, wallpaper sync, styles & typography", source: "pages/ThemesPage.qml" },
                { key: "bars", name: "Bars", icon: "toast", desc: "Classic, island, notch (iRiS), pill (Ricelin), clock & modules", source: "pages/BarsPage.qml" },
                { key: "effects", name: "Effects", icon: "blur_on", desc: "Blur, animations, surface transparency & low-power policy", source: "pages/EffectsPage.qml" },
                { key: "wallpapers", name: "Wallpapers", icon: "texture", desc: "Folders, skew switcher geometry & transitions", source: "pages/WallpapersPage.qml" },
                { key: "panels", name: "Panels", icon: "bottom_app_bar", desc: "Overview, notifications, OSD, Alt+Tab & tools", source: "pages/PanelsPage.qml" },
                { key: "widgets", name: "Widgets", icon: "widgets", desc: "Desktop widgets & plate styling", source: "pages/WidgetsPage.qml" }
            ]
        },
        {
            label: "Shell",
            pages: [
                { key: "sidebars", name: "Sidebars", icon: "side_navigation", desc: "Left/right sidebars, widths & widget toggles", source: "pages/SidebarsPage.qml" },
                { key: "shell-layout", name: "Shell Layout", icon: "dashboard_customize", desc: "Outer gaps, screen margins & surface placement", source: "pages/ShellLayoutPage.qml" },
                { key: "dock", name: "Dock", icon: "call_to_action", desc: "Style, position, previews, pinned apps & auto-hide", source: "pages/DockPage.qml" },
                { key: "dashboard", name: "Dashboard", icon: "space_dashboard", desc: "Hub cards, header, density & width", source: "pages/DashboardPage.qml" },
                { key: "orbit", name: "Orbit", icon: "hub", desc: "Orbital/stage mode, hot corner, geometry & navigation", source: "pages/OrbitPage.qml" },
                { key: "workspace-strip", name: "Workspace Strip", icon: "view_sidebar", desc: "Edge workspace navigation strip", source: "pages/WorkspaceStripPage.qml" }
            ]
        },
        {
            label: "System",
            pages: [
                { key: "system", name: "System", icon: "browse", desc: "Audio protection, battery, locale & security", source: "pages/SystemPage.qml" },
                { key: "ai", name: "AI", icon: "neurology", desc: "Providers, models, system prompt & voice", source: "pages/AiPage.qml" },
                { key: "services", name: "Services", icon: "settings", desc: "Idle/sleep timeouts, DND, weather, updates & screen time", source: "pages/ServicesPage.qml" },
                { key: "tools", name: "Tools", icon: "build", desc: "Screen recording, screenshots, OCR & color picker", source: "pages/ToolsPage.qml" },
                { key: "compositor", name: "Compositor", icon: "desktop_windows", desc: "Niri IPC status, config reload & modular files", source: "pages/CompositorPage.qml" },
                { key: "advanced", name: "Advanced", icon: "construction", desc: "Color generation targets, saturation & paths", source: "pages/AdvancedPage.qml" },
                { key: "autostart", name: "Autostart", icon: "rocket_launch", desc: "Niri session startup commands", source: "pages/AutostartPage.qml" }
            ]
        },
        {
            label: "Shortcuts",
            pages: [
                { key: "about", name: "About", icon: "info", desc: "Version, active theme & system summary", source: "pages/AboutPage.qml" },
                { key: "edit", name: "Edit", icon: "edit", desc: "Search and edit Niri keybindings", source: "pages/ShortcutsEditPage.qml" },
                { key: "overlay", name: "Overlay", icon: "keyboard", desc: "Cheatsheet overlay options", source: "pages/ShortcutsOverlayPage.qml" }
            ]
        }
    ]
}
