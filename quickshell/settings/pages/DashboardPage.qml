pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Dashboard Hub"
        icon: "space_dashboard"

        SettingSwitch { icon: "power_settings_new"; label: "Enable dashboard"; configKey: "dashboard.enable"; defaultValue: true }
        SettingSlider { icon: "aspect_ratio"; label: "Panel width ratio"; configKey: "dashboard.widthRatio"; from: 0.45; to: 0.85; stepSize: 0.02; defaultValue: 0.62 }
        SettingSwitch { icon: "title"; label: "Show greeting header"; configKey: "dashboard.showHeader"; defaultValue: true }
        SettingSwitch { icon: "power"; label: "Show session menu action"; configKey: "dashboard.showPowerButtons"; defaultValue: true }
    }
}
