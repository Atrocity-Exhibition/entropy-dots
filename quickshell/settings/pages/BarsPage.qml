pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.settings.ui

ColumnLayout {
    id: page
    spacing: 14

    readonly property string barStyle: Config.options?.bar?.style ?? "classic"

    SectionCard {
        title: "Bar Appearance & Layout"
        icon: "toast"

        SettingChoice {
            icon: "view_quilt"
            label: "Bar Type"
            configKey: "bar.style"
            defaultValue: "classic"
            choices: [
                { id: "classic", label: "Classic", icon: "toolbar" },
                { id: "island", label: "Island", icon: "linear_scale" },
                { id: "iris", label: "Notch (iRiS)", icon: "visibility" },
                { id: "pill", label: "Pill (Ricelin)", icon: "pill" }
            ]
        }

        SettingChoice {
            visible: ["classic", "island"].includes(page.barStyle)
            icon: "vertical_align_top"
            label: "Position"
            configKey: "bar.position"
            defaultValue: "top"
            choices: [
                { id: "top", label: "Top", icon: "arrow_upward" },
                { id: "bottom", label: "Bottom", icon: "arrow_downward" }
            ]
        }

        SettingSwitch {
            icon: "visibility_off"
            label: "Auto-hide bar"
            configKey: "bar.autoHide"
            defaultValue: false
        }

        SettingSlider {
            visible: ["classic", "island"].includes(page.barStyle)
            icon: "height"
            label: "Bar Height"
            configKey: "bar.height"
            from: 28
            to: 56
            stepSize: 1
            unit: " px"
            defaultValue: 38
        }

        SettingText {
            icon: "monitor"
            label: "Allowed Screens (comma-separated, empty = all)"
            placeholder: "e.g. eDP-1, HDMI-A-1"
            configKey: "bar.screens"
        }
    }

    SectionCard {
        title: "Behavior & Clock"
        icon: "schedule"

        SettingSwitch {
            icon: "av_timer"
            label: "Show seconds in clock"
            configKey: "bar.showClockSeconds"
            defaultValue: false
        }
        SettingSwitch {
            icon: "schedule"
            label: "12-hour format"
            configKey: "bar.time12h"
            defaultValue: false
        }
        SettingChoice {
            icon: "mouse"
            label: "Right-edge scroll action"
            configKey: "bar.rightScrollAction"
            defaultValue: "volume"
            choices: ["volume", "workspace", "none"]
        }
    }

    SectionCard {
        title: "Modules (Workspaces, Media, Tray)"
        icon: "view_module"

        SettingSlider {
            icon: "workspaces"
            label: "Shown Workspaces"
            configKey: "bar.workspaces.shown"
            from: 3
            to: 10
            stepSize: 1
            defaultValue: 5
        }
        SettingSwitch {
            icon: "format_list_numbered"
            label: "Always show workspace numbers"
            configKey: "bar.workspaces.alwaysShowNumbers"
            defaultValue: true
        }
        SettingSwitch {
            icon: "monitor"
            label: "Per-monitor workspaces"
            configKey: "bar.workspaces.perMonitor"
            defaultValue: true
        }
        SettingSwitch {
            icon: "music_note"
            label: "Always show media chip"
            configKey: "bar.media.alwaysVisible"
            defaultValue: false
        }
        SettingSlider {
            icon: "width"
            label: "Media max width"
            configKey: "bar.media.maxWidth"
            from: 120
            to: 480
            stepSize: 10
            unit: " px"
            defaultValue: 220
        }
        SettingSwitch { icon: "tray"; label: "Show System Tray"; configKey: "bar.tray.show"; defaultValue: true }
    }

    SectionCard {
        visible: page.barStyle === "pill"
        title: "Pill (Ricelin) Options"
        icon: "pill"

        SettingSlider { icon: "width"; label: "Rest width"; configKey: "bar.pill.restWidth"; from: 140; to: 360; stepSize: 4; unit: " px"; defaultValue: 220 }
        SettingSlider { icon: "height"; label: "Rest height"; configKey: "bar.pill.restHeight"; from: 28; to: 52; stepSize: 1; unit: " px"; defaultValue: 36 }
        SettingSlider { icon: "unfold_more"; label: "Expanded height"; configKey: "bar.pill.expandedHeight"; from: 56; to: 120; stepSize: 2; unit: " px"; defaultValue: 76 }
    }

    SectionCard {
        visible: page.barStyle === "iris"
        title: "Notch (iRiS) Options"
        icon: "visibility"

        SettingChoice { icon: "crop_square"; label: "Notch shape"; configKey: "bar.iris.shape"; defaultValue: "auto"; choices: ["auto", "round", "square"] }
        SettingSwitch { icon: "open_in_full"; label: "Expand notch on hover"; configKey: "bar.iris.hoverExpand"; defaultValue: true }
    }
}
