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

        SettingSwitch { icon: "hearing"; label: "Earbang protection"; description: "Cap volume ceiling at 100%"; configKey: "system.audio.earbangProtection"; defaultValue: true }
        SettingSlider { icon: "volume_up"; label: "Max allowed volume"; configKey: "system.audio.maxVolumePercent"; from: 50; to: 150; stepSize: 5; unit: "%"; defaultValue: 100 }
        SettingSlider { icon: "tune"; label: "Volume step per key press"; configKey: "system.audio.stepPercent"; from: 1; to: 15; stepSize: 1; unit: "%"; defaultValue: 5 }

        SettingAction {
            icon: Audio.muted ? "volume_off" : "volume_up"
            label: "Output: " + (Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%")
            buttonText: Audio.muted ? "Unmute" : "Mute"
            onActivated: Audio.toggleMute()
        }
    }

    SectionCard {
        title: "Security & Windows"
        icon: "lock"

        SettingSwitch { icon: "lock_clock"; label: "Lock screen before suspend"; configKey: "system.security.lockBeforeSleep"; defaultValue: true }
        SettingSwitch { icon: "close"; label: "Confirm before closing windows (Mod+Q)"; configKey: "system.closeConfirm.enable"; defaultValue: false }
    }
}
