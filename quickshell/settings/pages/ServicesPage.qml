pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Notifications Service"
        icon: "notifications"

        SettingAction {
            icon: "notifications_off"
            label: "Toggle Do Not Disturb"
            description: "Sends IPC toggle to the running shell's notification daemon"
            buttonText: "Toggle DND"
            onActivated: Quickshell.execDetached(["entropy", "ipc", "notifications", "toggleDnd"])
        }
        SettingAction {
            icon: "delete_sweep"
            label: "Clear Stored Notifications"
            buttonText: "Clear All"
            onActivated: Quickshell.execDetached(["entropy", "ipc", "notifications", "dismissAll"])
        }
    }
}
