pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: device?.isLaptopBattery ?? false
    readonly property bool charging: device?.state === UPowerDeviceState.Charging
    readonly property int percent: Math.round((device?.percentage ?? 0) * 100)
}
