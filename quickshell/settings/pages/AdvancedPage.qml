pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Color Generation & Targets"
        icon: "construction"

        SettingSwitch {
            icon: "sync"
            label: "Write generated themes to ~/.config targets"
            configKey: "appearance.applyTargets"
            defaultValue: true
        }
        SettingSlider { icon: "contrast"; label: "Accent color strength"; configKey: "advanced.colorStrength"; from: 0.2; to: 1.0; stepSize: 0.05; defaultValue: 0.65 }
        SettingSlider { icon: "terminal"; label: "Terminal saturation"; configKey: "advanced.terminalSaturation"; from: 0.2; to: 1.0; stepSize: 0.05; defaultValue: 0.75 }

        SettingSwitch { icon: "terminal"; label: "Foot terminal target"; configKey: "advanced.targets.foot"; defaultValue: true }
        SettingSwitch { icon: "folder"; label: "GTK 3/4 (Nautilus) target"; configKey: "advanced.targets.gtk"; defaultValue: true }
        SettingSwitch { icon: "code"; label: "Neovim color module"; configKey: "advanced.targets.nvim"; defaultValue: true }
        SettingSwitch { icon: "desktop_windows"; label: "Niri border/focus-ring colors"; configKey: "advanced.targets.niri"; defaultValue: true }
        SettingSwitch { icon: "info"; label: "Fastfetch palette"; configKey: "advanced.targets.fastfetch"; defaultValue: true }

        SettingAction {
            icon: "refresh"
            label: "Regenerate Active Theme"
            description: "Re-render templates for " + (Appearance.activeTheme?.name ?? Appearance.presetId)
            buttonText: "Run"
            accent: true
            onActivated: ThemeService.applyCurrent()
        }
    }

    SectionCard {
        title: "Diagnostics & Paths"
        icon: "folder_open"

        Text { text: "Config JSON: " + Config.configPath; color: Appearance.colors.colSubtext; font.pixelSize: 12 }
        Text { text: "Theme State: " + Appearance.stateDir; color: Appearance.colors.colSubtext; font.pixelSize: 12 }
    }
}
