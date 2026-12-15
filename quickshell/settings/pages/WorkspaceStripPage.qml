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
    }
}
