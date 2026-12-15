pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Niri Live Status"
        icon: "desktop_windows"

        Text {
            text: "Socket: " + (NiriService.connected ? "Connected" : "Disconnected")
                + "  ·  Workspaces: " + NiriService.workspaces.length
                + "  ·  Windows: " + NiriService.windows.length
            color: "#9ea3b0"
            font.pixelSize: 13
        }

        SettingAction {
            icon: "refresh"
            label: "Reload Niri Config"
            description: "Apply changes made to ~/.config/niri/config.d/*.kdl"
            buttonText: "Reload"
            accent: true
            onActivated: NiriService.action(["load-config-file"])
        }
        SettingAction {
            icon: "grid_view"
            label: "Toggle Niri Built-in Overview"
            buttonText: "Toggle"
            onActivated: NiriService.toggleOverview()
        }
    }

    SectionCard {
        title: "Modular Config Files"
        icon: "edit"

        function editConfig(file: string): void {
            Quickshell.execDetached(["foot", "nvim", (Quickshell.env("HOME") || "") + "/.config/niri/config.d/" + file])
        }

        SettingAction { icon: "keyboard"; label: "Input, Touchpad, Mouse & Cursor"; description: "~/.config/niri/config.d/10-input-and-cursor.kdl"; buttonText: "Edit"; onActivated: parent.editConfig("10-input-and-cursor.kdl") }
        SettingAction { icon: "view_column"; label: "Layout, Gaps, Borders & Overview"; description: "~/.config/niri/config.d/20-layout-and-overview.kdl"; buttonText: "Edit"; onActivated: parent.editConfig("20-layout-and-overview.kdl") }
        SettingAction { icon: "apps"; label: "Window Rules & Corner Radius"; description: "~/.config/niri/config.d/30-window-rules.kdl"; buttonText: "Edit"; onActivated: parent.editConfig("30-window-rules.kdl") }
        SettingAction { icon: "animation"; label: "Spring & Duration Animations"; description: "~/.config/niri/config.d/60-animations.kdl"; buttonText: "Edit"; onActivated: parent.editConfig("60-animations.kdl") }
    }
}
