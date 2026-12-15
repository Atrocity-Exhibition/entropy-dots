pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Cheatsheet Overlay"
        icon: "keyboard"

        SettingSwitch { icon: "apps"; label: "Show category icons"; configKey: "shortcuts.showIcons"; defaultValue: true }
        SettingSwitch { icon: "density_small"; label: "Compact rows"; configKey: "shortcuts.compact"; defaultValue: false }
        SettingAction {
            icon: "keyboard"
            label: "Open Cheatsheet Overlay"
            description: "Requires entropy shell running (or Mod+/)"
            buttonText: "Toggle"
            onActivated: Quickshell.execDetached(["entropy", "cheatsheet", "toggle"])
        }
    }
}
