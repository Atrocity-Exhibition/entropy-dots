pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 24

    SectionCard {
        title: "entropy-dots"
        description: "Modular Niri + Quickshell rebuild (ii/Material design, Orbit, skew wallpaper switcher, 30 Gogh themes)"

        SettingRow {
            icon: "palette"
            label: "Active Theme"
            valueText: (Appearance.activeTheme?.name ?? Appearance.presetId) + (Appearance.matchWallpaper ? " (Wallpaper Sync)" : "")
        }
        SettingRow {
            icon: "desktop_windows"
            label: "Niri IPC"
            valueText: NiriService.connected ? "Connected" : "Offline"
        }
        SettingRow {
            icon: "favorite"
            label: "Design System"
            valueText: "Inspired by iNiR & illogical-impulse"
        }
    }
}
