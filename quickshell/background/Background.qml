pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    // Fallback backdrop only when no wallpaper is configured (awww renders wallpapers)
    Variants {
        model: Wallpapers.currentWallpaper.length === 0 ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            color: Appearance.colors.colLayer0
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:entropy-background"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
        }
    }
}
