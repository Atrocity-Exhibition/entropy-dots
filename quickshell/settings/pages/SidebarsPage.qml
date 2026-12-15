pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Sidebar Geometry & Behavior"
        icon: "side_navigation"

        SettingSlider { icon: "width"; label: "Left sidebar width"; configKey: "sidebars.leftWidth"; from: 280; to: 520; stepSize: 10; unit: " px"; defaultValue: 360 }
        SettingSlider { icon: "width"; label: "Right sidebar width"; configKey: "sidebars.rightWidth"; from: 280; to: 520; stepSize: 10; unit: " px"; defaultValue: 360 }
        SettingSwitch { icon: "window"; label: "Show open windows in left sidebar"; configKey: "sidebars.showWindowsInLeft"; defaultValue: true }
        SettingText { icon: "monitor"; label: "Allowed screens (empty = all)"; placeholder: "eDP-1, DP-1"; configKey: "sidebars.screens" }
    }

    SectionCard {
        title: "Right Sidebar Widgets"
        icon: "widgets"

        Repeater {
            model: [
                { id: "controls", label: "Quick toggles grid", icon: "toggle_on" },
                { id: "media", label: "Media player card", icon: "music_note" }
            ]
            delegate: SettingSwitch {
                required property var modelData
                readonly property var list: Config.options?.sidebars?.widgets ?? ["week", "media", "controls", "note"]
                icon: modelData.icon
                label: modelData.label
                checked: list.includes(modelData.id)
                onToggled: on => {
                    const next = on
                        ? (list.includes(modelData.id) ? list : list.concat([modelData.id]))
                        : list.filter(w => w !== modelData.id)
                    Config.setValue("sidebars.widgets", next)
                }
            }
        }
    }
}
