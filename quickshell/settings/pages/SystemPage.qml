pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Audio"
        icon: "volume_up"

        SettingSwitch { icon: "hearing"; label: "Earbang protection"; description: "Prevent sudden jumps above safe ceiling"; configKey: "system.audio.earbangProtection"; defaultValue: true }
        SettingSlider { icon: "volume_up"; label: "Max allowed volume"; configKey: "system.audio.maxVolumePercent"; from: 50; to: 150; stepSize: 5; unit: "%"; defaultValue: 100 }
        SettingSlider { icon: "tune"; label: "Volume step per key press"; configKey: "system.audio.stepPercent"; from: 1; to: 15; stepSize: 1; unit: "%"; defaultValue: 5 }

        RowLayout {
            spacing: 8
            SettingAction {
                icon: Audio.muted ? "volume_off" : "volume_up"
                label: "Output: " + (Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%")
                buttonText: Audio.muted ? "Unmute" : "Mute"
                onActivated: Audio.toggleMute()
            }
        }
    }

    SectionCard {
        title: "Battery & Power"
        icon: "battery_android_full"

        SettingSlider { icon: "battery_alert"; label: "Low battery warning"; configKey: "system.battery.lowWarning"; from: 5; to: 40; stepSize: 5; unit: "%"; defaultValue: 20 }
        SettingSlider { icon: "dangerous"; label: "Critical warning"; configKey: "system.battery.criticalWarning"; from: 3; to: 20; stepSize: 1; unit: "%"; defaultValue: 10 }
        SettingSwitch { icon: "bedtime"; label: "Automatic suspend on critical battery"; configKey: "system.battery.autoSuspend"; defaultValue: false }
        SettingSlider { icon: "battery_charging_full"; label: "Suspend threshold"; configKey: "system.battery.suspendPercent"; from: 2; to: 15; stepSize: 1; unit: "%"; defaultValue: 5 }
    }

    SectionCard {
        title: "Locale & Security"
        icon: "lock"

        SettingChoice { icon: "thermostat"; label: "Temperature unit"; configKey: "system.locale.tempUnit"; defaultValue: "C"; choices: ["C", "F"] }
        SettingText { icon: "language"; label: "Interface language code"; placeholder: "en_US"; configKey: "system.locale.language" }
        SettingSwitch { icon: "lock_clock"; label: "Lock screen before sleep"; configKey: "system.security.lockBeforeSleep"; defaultValue: true }
        SettingSwitch { icon: "key"; label: "Unlock keyring on session unlock"; configKey: "system.security.unlockKeyring"; defaultValue: true }
        SettingSwitch { icon: "close"; label: "Confirm before closing windows (Mod+Q)"; configKey: "system.closeConfirm.enable"; defaultValue: false }
    }
}
