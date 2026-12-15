pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Idle & Sleep"
        icon: "bedtime"

        SettingSlider { icon: "aod"; label: "Rest screen after"; configKey: "services.idle.restMinutes"; from: 0; to: 30; stepSize: 1; unit: " min"; defaultValue: 0 }
        SettingSlider { icon: "monitor"; label: "Screen off after"; configKey: "services.idle.screenOffMinutes"; from: 0; to: 60; stepSize: 1; unit: " min"; defaultValue: 10 }
        SettingSlider { icon: "lock"; label: "Lock after"; configKey: "services.idle.lockMinutes"; from: 0; to: 60; stepSize: 1; unit: " min"; defaultValue: 15 }
        SettingSlider { icon: "power_settings_new"; label: "Suspend after"; configKey: "services.idle.suspendMinutes"; from: 0; to: 120; stepSize: 5; unit: " min"; defaultValue: 30 }
        SettingSwitch { icon: "coffee"; label: "Keep awake (Caffeine)"; configKey: "services.idle.caffeine"; defaultValue: false }
        SettingSwitch { icon: "battery_std"; label: "Separate timeouts on battery"; configKey: "services.idle.separateBattery"; defaultValue: false }
    }

    SectionCard {
        title: "Notifications, Weather & Updates"
        icon: "settings"

        SettingSwitch {
            icon: "notifications_off"
            label: "Do Not Disturb (Silence popups)"
            checked: Notifications.silent
            onToggled: v => Notifications.silent = v
        }
        SettingAction {
            icon: "delete_sweep"
            label: "Stored notifications: " + Notifications.list.length
            buttonText: "Clear All"
            onActivated: Notifications.dismissAll()
        }
        SettingText { icon: "cloud"; label: "Weather city"; placeholder: "Auto or City name"; configKey: "services.weather.city" }
        SettingSlider { icon: "deployed_code_update"; label: "Update check interval"; configKey: "services.updates.checkIntervalMinutes"; from: 15; to: 360; stepSize: 15; unit: " min"; defaultValue: 60 }
        SettingSwitch { icon: "av_timer"; label: "Track Screen Time"; configKey: "services.screenTime.enable"; defaultValue: false }
    }
}
