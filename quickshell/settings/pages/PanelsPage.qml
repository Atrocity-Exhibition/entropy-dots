pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Enabled Surfaces"
        icon: "bottom_app_bar"
        description: "ControlPanel is omitted by design; use Overview, Notifications, OSD, and Tools."

        SettingSwitch { icon: "search"; label: "Overview launcher"; configKey: "panels.overview"; defaultValue: true }
        SettingSwitch { icon: "notifications"; label: "Notification popups"; configKey: "panels.notifications"; defaultValue: true }
        SettingSwitch { icon: "volume_up"; label: "On-screen display (OSD)"; configKey: "panels.osd"; defaultValue: true }
        SettingSwitch { icon: "build"; label: "Floating tools overlay"; configKey: "panels.tools"; defaultValue: true }
    }

    SectionCard {
        title: "Notifications & OSD"
        icon: "notifications_active"

        SettingSlider { icon: "timer"; label: "Notification popup timeout"; configKey: "panels.notificationTimeoutMs"; from: 1500; to: 15000; stepSize: 500; unit: " ms"; defaultValue: 5000 }
        SettingChoice { icon: "place"; label: "Popup corner"; configKey: "panels.notificationPosition"; defaultValue: "topRight"; choices: ["topRight", "topLeft", "bottomRight", "bottomLeft"] }
        SettingSlider { icon: "av_timer"; label: "OSD timeout"; configKey: "panels.osdTimeoutMs"; from: 600; to: 4000; stepSize: 100; unit: " ms"; defaultValue: 1600 }
    }

    SectionCard {
        title: "Alt+Tab Switcher & Clipboard"
        icon: "swap_horiz"

        SettingSwitch { icon: "tab"; label: "Enable Alt+Tab switcher"; configKey: "panels.altSwitcher.enable"; defaultValue: true }
        SettingSwitch { icon: "history"; label: "Most recently used order"; configKey: "panels.altSwitcher.mostRecentFirst"; defaultValue: true }
        SettingSwitch { icon: "preview"; label: "Show window previews"; configKey: "panels.altSwitcher.showOverview"; defaultValue: true }
        SettingSlider { icon: "content_paste"; label: "Clipboard history limit"; configKey: "panels.clipboardLimit"; from: 20; to: 200; stepSize: 10; defaultValue: 60 }
    }
}
