pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Desktop Widgets"
        icon: "widgets"

        SettingSwitch { icon: "schedule"; label: "Clock widget"; configKey: "widgets.clock.enable"; defaultValue: false }
        SettingSwitch { icon: "partly_cloudy_day"; label: "Weather widget"; configKey: "widgets.weather.enable"; defaultValue: false }
        SettingSwitch { icon: "music_note"; label: "Media controls widget"; configKey: "widgets.media.enable"; defaultValue: false }
        SettingSwitch { icon: "monitoring"; label: "System monitor widget"; configKey: "widgets.systemMonitor.enable"; defaultValue: false }
        SettingSwitch { icon: "calendar_month"; label: "Calendar widget"; configKey: "widgets.calendar.enable"; defaultValue: false }
        SettingSwitch { icon: "checklist"; label: "Todo widget"; configKey: "widgets.todo.enable"; defaultValue: false }
        SettingSwitch { icon: "sticky_note_2"; label: "Notes widget"; configKey: "widgets.notes.enable"; defaultValue: false }
        SettingSwitch { icon: "graphic_eq"; label: "Audio visualizer widget"; configKey: "widgets.visualizer.enable"; defaultValue: false }
    }

    SectionCard {
        title: "Widget Plate & Appearance"
        icon: "style"

        SettingChoice { icon: "palette"; label: "Widget design"; configKey: "widgets.design"; defaultValue: "individual"; choices: ["individual", "instrument", "iris"] }
        SettingSlider { icon: "opacity"; label: "Background opacity"; configKey: "widgets.opacity"; from: 0.2; to: 1.0; stepSize: 0.05; defaultValue: 0.72 }
        SettingSwitch { icon: "border_outer"; label: "Show widget border"; configKey: "widgets.showBorder"; defaultValue: true }
    }
}
