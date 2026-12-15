pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Motion & Animations"
        icon: "animation"

        SettingSwitch {
            icon: "motion_photos_on"
            label: "Enable animations"
            configKey: "appearance.animations"
            defaultValue: true
        }
        SettingSlider {
            icon: "speed"
            label: "Animation speed multiplier"
            configKey: "appearance.animationSpeed"
            from: 0.3
            to: 2.0
            stepSize: 0.1
            unit: "x"
            defaultValue: 1.0
        }
    }

    SectionCard {
        title: "Blur, Transparency & Glass"
        icon: "blur_on"

        SettingSwitch {
            icon: "blur_circular"
            label: "Enable background blur"
            configKey: "appearance.blur"
            defaultValue: true
        }
        SettingSlider {
            icon: "blur_linear"
            label: "Blur strength"
            configKey: "appearance.blurStrength"
            from: 0
            to: 100
            stepSize: 5
            unit: "%"
            defaultValue: 70
        }
        SettingSwitch {
            icon: "opacity"
            label: "Surface transparency"
            configKey: "appearance.transparency"
            defaultValue: false
        }
        SettingSlider {
            icon: "contrast"
            label: "Surface opacity"
            configKey: "appearance.backgroundOpacity"
            from: 0.4
            to: 1.0
            stepSize: 0.02
            defaultValue: 0.92
        }
        SettingSlider {
            icon: "brightness_low"
            label: "Overlay scrim dim"
            configKey: "appearance.scrimDim"
            from: 0
            to: 80
            stepSize: 5
            unit: "%"
            defaultValue: 35
        }
        SettingSwitch {
            icon: "battery_saver"
            label: "Low-power rendering policy"
            description: "Disable blur and heavy effects to save battery"
            configKey: "appearance.lowPower"
            defaultValue: false
        }
    }
}
