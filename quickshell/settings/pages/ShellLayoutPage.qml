pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Surface Margins & Gaps"
        icon: "dashboard_customize"

        SettingSlider { icon: "space_bar"; label: "Outer gaps"; configKey: "shellLayout.gapsOut"; from: 0; to: 24; stepSize: 1; unit: " px"; defaultValue: 8 }
        SettingSlider { icon: "vertical_align_top"; label: "Top margin"; configKey: "shellLayout.marginTop"; from: 0; to: 32; stepSize: 1; unit: " px"; defaultValue: 8 }
        SettingSlider { icon: "vertical_align_bottom"; label: "Bottom margin"; configKey: "shellLayout.marginBottom"; from: 0; to: 32; stepSize: 1; unit: " px"; defaultValue: 8 }
        SettingSlider { icon: "align_horizontal_left"; label: "Left margin"; configKey: "shellLayout.marginLeft"; from: 0; to: 32; stepSize: 1; unit: " px"; defaultValue: 10 }
        SettingSlider { icon: "align_horizontal_right"; label: "Right margin"; configKey: "shellLayout.marginRight"; from: 0; to: 32; stepSize: 1; unit: " px"; defaultValue: 10 }
    }

    SectionCard {
        title: "Active Surface Summary"
        icon: "layers"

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
    }
}
