pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "entropy-dots"
        icon: "info"
        description: "Modular Niri + Quickshell rebuild (ii/Material design, Orbit, skew wallpaper switcher, 30 Gogh themes)"

        RowLayout {
            spacing: 10
            MaterialSymbol { text: "palette"; iconSize: 18; color: Appearance.colors.colPrimary }
            Text {
                text: "Active Theme: " + (Appearance.activeTheme?.name ?? Appearance.presetId) + (Appearance.matchWallpaper ? " (Wallpaper Sync)" : "")
                color: Appearance.colors.colOnLayer1
                font.pixelSize: 13
            }
        }
        RowLayout {
            spacing: 10
            MaterialSymbol { text: "desktop_windows"; iconSize: 18; color: Appearance.colors.colPrimary }
            Text {
                text: "Niri IPC: " + (NiriService.connected ? "Connected" : "Offline")
                color: Appearance.colors.colOnLayer1
                font.pixelSize: 13
            }
        }
        RowLayout {
            spacing: 10
            MaterialSymbol { text: "favorite"; iconSize: 18; color: Appearance.colors.colSecondary; fill: 1 }
            Text {
                text: "Inspired by iNiR & illogical-impulse"
                color: Appearance.colors.colSubtext
                font.pixelSize: 12
            }
        }
    }
}
