pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Dock Appearance & Behavior"
        icon: "call_to_action"

        SettingSwitch { icon: "power_settings_new"; label: "Enable dock"; configKey: "dock.enable"; defaultValue: true }
        SettingChoice {
            icon: "style"
            label: "Dock style"
            configKey: "dock.style"
            defaultValue: "notch"
            choices: ["classic", "notch", "island"]
        }
        SettingChoice {
            icon: "vertical_align_bottom"
            label: "Position"
            configKey: "dock.position"
            defaultValue: "bottom"
            choices: ["bottom", "top"]
        }
        SettingSwitch { icon: "visibility_off"; label: "Auto-hide (hover to reveal)"; configKey: "dock.hoverToReveal"; defaultValue: true }
        SettingSlider { icon: "height"; label: "Dock height"; configKey: "dock.height"; from: 42; to: 84; stepSize: 2; unit: " px"; defaultValue: 58 }
        SettingSlider { icon: "apps"; label: "Icon size"; configKey: "dock.iconSize"; from: 20; to: 48; stepSize: 1; unit: " px"; defaultValue: 28 }
    }

    SectionCard {
        title: "Indicators & Apps"
        icon: "apps"

        SettingSwitch { icon: "invert_colors"; label: "Monochrome icons"; configKey: "dock.monochromeIcons"; defaultValue: false }
        SettingSwitch { icon: "splitscreen"; label: "Separate pinned from running apps"; configKey: "dock.separatePinnedFromRunning"; defaultValue: true }
        SettingSwitch { icon: "fiber_manual_record"; label: "Show running window dots"; configKey: "dock.showWindowDots"; defaultValue: true }
        SettingSwitch { icon: "preview"; label: "Hover window previews"; configKey: "dock.hoverPreview"; defaultValue: true }
        SettingText {
            icon: "push_pin"
            label: "Pinned app IDs (comma-separated)"
            placeholder: "org.gnome.Nautilus, foot, zen-browser"
            textValue: (Config.options?.dock?.pinned ?? ["org.gnome.Nautilus", "foot", "zen-browser"]).join(", ")
            onCommitted: v => Config.setValue("dock.pinned", v.split(",").map(s => s.trim()).filter(Boolean))
        }
        SettingText { icon: "monitor"; label: "Allowed screens (empty = all)"; placeholder: "eDP-1"; configKey: "dock.screens" }
    }
}
