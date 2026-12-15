pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Wallpaper Source"
        icon: "folder"

        SettingText {
            icon: "folder_open"
            label: "Wallpaper Folder"
            placeholder: "~/Pictures/Wallpapers"
            textValue: Wallpapers.folder
            onCommitted: v => Wallpapers.setFolder(v)
        }

        SettingSwitch {
            icon: "palette"
            label: "Sync theme colors from wallpaper"
            description: "Also available under Appearance > Themes"
            checked: Appearance.matchWallpaper
            onToggled: v => ThemeService.setMatchWallpaper(v)
        }

        SettingAction {
            icon: "view_week"
            label: "Open Skew Wallpaper Switcher"
            buttonText: "Open"
            accent: true
            onActivated: GlobalStates.wallpaperSwitcherOpen = true
        }
    }

    SectionCard {
        title: "Skew Switcher Geometry"
        icon: "view_week"

        SettingSlider { icon: "height"; label: "Card height"; configKey: "wallpaper.skew.cardHeight"; from: 220; to: 520; stepSize: 10; unit: " px"; defaultValue: 360 }
        SettingSlider { icon: "width"; label: "Collapsed slice width"; configKey: "wallpaper.skew.sliceWidth"; from: 60; to: 180; stepSize: 5; unit: " px"; defaultValue: 110 }
        SettingSlider { icon: "aspect_ratio"; label: "Focused card width"; configKey: "wallpaper.skew.expandedWidth"; from: 320; to: 720; stepSize: 10; unit: " px"; defaultValue: 520 }
        SettingSlider { icon: "line_curve"; label: "Skew slant"; configKey: "wallpaper.skew.skewExtent"; from: 0; to: 64; stepSize: 2; unit: " px"; defaultValue: 34 }
    }

    SectionCard {
        title: "Transitions & Backdrop"
        icon: "transition_fade"

        SettingChoice {
            icon: "animation"
            label: "awww Transition Type"
            configKey: "wallpaper.transitionType"
            defaultValue: "grow"
            choices: ["grow", "fade", "wipe", "outer", "random", "none"]
        }
        SettingSlider { icon: "timer"; label: "Transition duration"; configKey: "wallpaper.transitionDurationMs"; from: 0; to: 2000; stepSize: 50; unit: " ms"; defaultValue: 600 }
        SettingSwitch { icon: "monitor"; label: "Per-monitor wallpapers"; configKey: "wallpaper.multiMonitor"; defaultValue: false }
        SettingSwitch { icon: "battery_saver"; label: "Pause animated wallpapers on battery"; configKey: "wallpaper.pauseOnBattery"; defaultValue: true }
        SettingSwitch { icon: "blur_on"; label: "Backdrop blur for overview/lock"; configKey: "wallpaper.backdropBlur"; defaultValue: true }
    }
}
