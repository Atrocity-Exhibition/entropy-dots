pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Orbit Workspace Navigator"
        icon: "hub"

        SettingSwitch { icon: "power_settings_new"; label: "Enable Orbit"; configKey: "orbit.enable"; defaultValue: true }
        SettingChoice {
            icon: "view_carousel"
            label: "Stage Mode"
            configKey: "orbit.stageMode"
            defaultValue: "orbital"
            choices: [
                { id: "orbital", label: "Orbital", icon: "hub" },
                { id: "stage", label: "Stage", icon: "view_week" }
            ]
        }
        SettingSwitch { icon: "preview"; label: "Show live window previews"; configKey: "orbit.showPreviews"; defaultValue: true }
        SettingSwitch { icon: "label"; label: "Show workspace labels"; configKey: "orbit.showWorkspaceLabels"; defaultValue: true }
        SettingSwitch { icon: "wallpaper"; label: "Show workspace wallpaper"; configKey: "orbit.showWorkspaceWallpaper"; defaultValue: true }
    }

    SectionCard {
        title: "Hot Corner & Navigation"
        icon: "near_me"

        SettingSwitch { icon: "touch_app"; label: "Enable hot corner"; configKey: "orbit.hotCornerEnable"; defaultValue: true }
        SettingChoice {
            icon: "crop_free"
            label: "Hot corner position"
            configKey: "orbit.hotCorner"
            defaultValue: "bottomRight"
            choices: ["topLeft", "topRight", "bottomLeft", "bottomRight"]
        }
        SettingSlider { icon: "timer"; label: "Hot corner dwell"; configKey: "orbit.hotCornerDwellMs"; from: 0; to: 500; stepSize: 25; unit: " ms"; defaultValue: 0 }
        SettingSwitch { icon: "mouse"; label: "Scroll wheel navigation"; configKey: "orbit.scrollNavigation"; defaultValue: true }
        SettingSwitch { icon: "swap_horiz"; label: "Switch workspace on scroll"; configKey: "orbit.scrollSwitchWorkspace"; defaultValue: true }
        SettingSwitch { icon: "keyboard"; label: "Keyboard navigation"; configKey: "orbit.keyboardNavigation"; defaultValue: true }
        SettingSwitch { icon: "close"; label: "Close Orbit after selecting window"; configKey: "orbit.closeOnSelect"; defaultValue: true }
    }

    SectionCard {
        title: "Orbital Geometry & Backdrop"
        icon: "tune"

        SettingSlider { icon: "center_focus_strong"; label: "Core workspace size"; configKey: "orbit.coreSizePercent"; from: 36; to: 62; stepSize: 2; unit: "%"; defaultValue: 48 }
        SettingSlider { icon: "blur_circular"; label: "Satellite workspace size"; configKey: "orbit.satelliteSizePercent"; from: 28; to: 60; stepSize: 2; unit: "%"; defaultValue: 42 }
        SettingSlider { icon: "view_column"; label: "Visible workspaces"; configKey: "orbit.visibleWorkspaces"; from: 3; to: 7; stepSize: 2; defaultValue: 5 }
        SettingSwitch { icon: "blur_on"; label: "Backdrop blur"; configKey: "orbit.backdropBlurEnable"; defaultValue: true }
        SettingSlider { icon: "brightness_low"; label: "Backdrop scrim dim"; configKey: "orbit.scrimDim"; from: 0; to: 80; stepSize: 5; unit: "%"; defaultValue: 35 }
    }
}
