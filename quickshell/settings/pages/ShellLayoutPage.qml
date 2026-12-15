pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    spacing: 24

    SectionCard {
        title: "Active Surface Layout"

        SettingRow {
            icon: "toolbar"
            label: "Bar"
            valueText: (Config.options?.bar?.style ?? "classic") + " (" + (Config.options?.bar?.position ?? "top") + ")"
        }
        SettingRow {
            icon: "call_to_action"
            label: "Dock"
            valueText: (Config.options?.dock?.enable ?? true)
                ? ((Config.options?.dock?.style ?? "notch") + " at " + (Config.options?.dock?.position ?? "bottom"))
                : "disabled"
        }
        SettingRow {
            icon: "view_sidebar"
            label: "Workspace Strip"
            valueText: (Config.options?.workspaceStrip?.enable ?? false)
                ? (Config.options?.workspaceStrip?.edge ?? "left")
                : "disabled"
        }
        SettingChoice {
            icon: "vertical_align_top"
            label: "Bar Position"
            configKey: "bar.position"
            defaultValue: "top"
            choices: ["top", "bottom"]
        }
        SettingChoice {
            icon: "vertical_align_bottom"
            label: "Dock Position"
            configKey: "dock.position"
            defaultValue: "bottom"
            choices: ["bottom", "top"]
        }
    }
}
