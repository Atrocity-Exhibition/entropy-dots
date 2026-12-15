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

    SectionCard {
        title: "Idle & Sleep"
        icon: "bedtime"

        SettingSwitch {
            icon: "local_cafe"
            label: "Caffeine (inhibit idle timers)"
            description: "Keeps screen awake and disables idle lock/suspend while enabled"
            configKey: "services.idle.caffeine"
            defaultValue: false
        }
        SettingSlider {
            icon: "monitor"
            label: "Screen off timeout"
            description: "Minutes of inactivity before powering off monitors (0 = never)"
            configKey: "services.idle.screenOffMinutes"
            from: 0
            to: 60
            stepSize: 1
            unit: " min"
            defaultValue: 10
        }
        SettingSlider {
            icon: "lock_clock"
            label: "Idle lock timeout"
            description: "Minutes of inactivity before showing the lock screen (0 = never)"
            configKey: "services.idle.lockMinutes"
            from: 0
            to: 90
            stepSize: 1
            unit: " min"
            defaultValue: 15
        }
        SettingSlider {
            icon: "dark_mode"
            label: "Auto-suspend timeout"
            description: "Minutes of inactivity before suspending the system (0 = never)"
            configKey: "services.idle.suspendMinutes"
            from: 0
            to: 120
            stepSize: 5
            unit: " min"
            defaultValue: 30
        }
    }
}
