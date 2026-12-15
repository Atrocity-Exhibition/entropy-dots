pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

Singleton {
    id: root

    readonly property bool caffeine: Config.options?.services?.idle?.caffeine ?? false
    readonly property int screenOffMinutes: Config.options?.services?.idle?.screenOffMinutes ?? 10
    readonly property int lockMinutes: Config.options?.services?.idle?.lockMinutes ?? 15
    readonly property int suspendMinutes: Config.options?.services?.idle?.suspendMinutes ?? 30

    Timer {
        id: suspendDelay
        interval: 250 // Wait a frame cycle so lock surface binds before suspend freezes compositing.
        onTriggered: Quickshell.execDetached(["systemctl", "suspend"])
    }

    function lockAndSuspend(): void {
        const shouldLock = Config.options?.system?.security?.lockBeforeSleep ?? true
        if (shouldLock && !GlobalStates.lockOpen) {
            GlobalStates.lockOpen = true
            suspendDelay.restart()
        } else {
            Quickshell.execDetached(["systemctl", "suspend"])
        }
    }

    IdleMonitor {
        enabled: !root.caffeine && root.screenOffMinutes > 0
        timeout: Math.max(1, root.screenOffMinutes * 60)
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle)
                Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"])
        }
    }

    IdleMonitor {
        enabled: !root.caffeine && root.lockMinutes > 0
        timeout: Math.max(1, root.lockMinutes * 60)
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle)
                GlobalStates.lockOpen = true
        }
    }

    IdleMonitor {
        enabled: !root.caffeine && root.suspendMinutes > 0
        timeout: Math.max(1, root.suspendMinutes * 60)
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle)
                root.lockAndSuspend()
        }
    }
}
