pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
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
            onActivated: Quickshell.execDetached(["entropy", "ipc", "wallpaperSwitcher", "open"])
        }
    }

    SectionCard {
        title: "Skew Switcher Geometry"
        icon: "view_week"

        SettingSlider { icon: "height"; label: "Base card height"; configKey: "wallpaper.skew.cardHeight"; from: 260; to: 680; stepSize: 10; unit: " px"; defaultValue: 520 }
        SettingSlider { icon: "width"; label: "Collapsed slice width"; configKey: "wallpaper.skew.sliceWidth"; from: 60; to: 220; stepSize: 5; unit: " px"; defaultValue: 135 }
        SettingSlider { icon: "aspect_ratio"; label: "Focused card width"; configKey: "wallpaper.skew.expandedWidth"; from: 420; to: 1200; stepSize: 10; unit: " px"; defaultValue: 924 }
        SettingSlider { icon: "line_curve"; label: "Skew slant"; configKey: "wallpaper.skew.skewExtent"; from: 0; to: 64; stepSize: 1; unit: " px"; defaultValue: 35 }
    }

    SectionCard {
        title: "awww Transitions"
        icon: "transition_fade"

        SettingChoice {
            icon: "animation"
            label: "awww Transition Type"
            configKey: "wallpaper.transitionType"
            defaultValue: "grow"
            choices: ["grow", "fade", "wipe", "outer", "random", "none"]
        }
        SettingSlider { icon: "timer"; label: "Transition duration"; configKey: "wallpaper.transitionDurationMs"; from: 0; to: 2000; stepSize: 50; unit: " ms"; defaultValue: 600 }
    }
}
