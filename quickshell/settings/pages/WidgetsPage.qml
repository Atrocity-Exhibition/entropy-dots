pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Desktop Widgets"
        icon: "widgets"
        description: "Additional desktop widgets (weather, media, monitor) will be added in future modules."

        SettingSwitch { icon: "schedule"; label: "Clock widget"; configKey: "widgets.clock.enable"; defaultValue: false }
    }
}
