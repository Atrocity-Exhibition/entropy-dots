pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Active Surface Layout"
        icon: "dashboard_customize"

        Text {
            text: "Bar: " + (Config.options?.bar?.style ?? "classic") + " (" + (Config.options?.bar?.position ?? "top") + ")"
            color: Appearance.colors.colOnLayer1; font.pixelSize: 13
        }
        Text {
            text: "Dock: " + ((Config.options?.dock?.enable ?? true) ? ((Config.options?.dock?.style ?? "notch") + " at " + (Config.options?.dock?.position ?? "bottom")) : "disabled")
            color: Appearance.colors.colOnLayer1; font.pixelSize: 13
        }
        Text {
            text: "Workspace Strip: " + ((Config.options?.workspaceStrip?.enable ?? false) ? (Config.options?.workspaceStrip?.edge ?? "left") : "disabled")
            color: Appearance.colors.colOnLayer1; font.pixelSize: 13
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
