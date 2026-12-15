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

        Repeater {
            model: [
                { file: "10-input-and-cursor.kdl", label: "Input, Touchpad, Mouse & Cursor", icon: "keyboard" },
                { file: "20-layout-and-overview.kdl", label: "Layout, Gaps, Borders & Overview", icon: "view_column" },
                { file: "30-window-rules.kdl", label: "Window Rules & Corner Radius", icon: "apps" },
                { file: "60-animations.kdl", label: "Spring & Duration Animations", icon: "animation" }
            ]
            delegate: SettingAction {
                required property var modelData
                icon: modelData.icon
                label: modelData.label
                description: "~/.config/niri/config.d/" + modelData.file
                buttonText: "Edit"
                onActivated: Quickshell.execDetached(["foot", "nvim", (Quickshell.env("HOME") || "") + "/.config/niri/config.d/" + modelData.file])
            }
        }
    }
}
