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

        readonly property var widgetList: Config.options?.sidebars?.widgets ?? ["week", "media", "controls", "note"]

        function toggleWidget(id: string, on: bool): void {
            const next = on
                ? (widgetList.includes(id) ? widgetList : widgetList.concat([id]))
                : widgetList.filter(w => w !== id)
            Config.setValue("sidebars.widgets", next)
        }

        SettingSwitch {
            icon: "toggle_on"
            label: "Quick toggles grid"
            checked: parent.widgetList.includes("controls")
            onToggled: on => parent.toggleWidget("controls", on)
        }
        SettingSwitch {
            icon: "music_note"
            label: "Media player card"
            checked: parent.widgetList.includes("media")
            onToggled: on => parent.toggleWidget("media", on)
        }
    }
}
