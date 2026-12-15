pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Workspace Strip"
        icon: "view_sidebar"

        SettingSwitch { icon: "power_settings_new"; label: "Enable workspace strip"; configKey: "workspaceStrip.enable"; defaultValue: false }
        SettingChoice { icon: "align_horizontal_left"; label: "Screen edge"; configKey: "workspaceStrip.edge"; defaultValue: "left"; choices: ["left", "right"] }
        SettingSwitch { icon: "visibility_off"; label: "Auto-hide strip"; configKey: "workspaceStrip.autoHide"; defaultValue: false }
        SettingSwitch { icon: "format_list_numbered"; label: "Show workspace numbers"; configKey: "workspaceStrip.showNumbers"; defaultValue: true }
        SettingSwitch { icon: "apps"; label: "Show app icons"; configKey: "workspaceStrip.showAppIcons"; defaultValue: false }
        SettingSlider { icon: "width"; label: "Strip width"; configKey: "workspaceStrip.width"; from: 20; to: 48; stepSize: 2; unit: " px"; defaultValue: 28 }
    }
}
