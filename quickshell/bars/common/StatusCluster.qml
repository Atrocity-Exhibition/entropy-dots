pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.core
import qs.services

RowLayout {
    id: root
    property bool showTray: Config.options?.bar?.tray?.show ?? true
    property bool compact: false
    spacing: compact ? 8 : 12

    readonly property bool showSeconds: Config.options?.bar?.showClockSeconds ?? false
    readonly property bool time12h: Config.options?.bar?.time12h ?? false
    readonly property string scrollAction: Config.options?.bar?.rightScrollAction ?? "volume"
    readonly property string timeFmt: (showSeconds ? (time12h ? "hh:mm:ss AP" : "hh:mm:ss") : (time12h ? "hh:mm AP" : "hh:mm"))

    RowLayout {
        visible: root.showTray && trayRepeater.count > 0
        spacing: 6
        Repeater {
            id: trayRepeater
            model: SystemTray.items
            delegate: MouseArea {
                id: trayBtn
                required property SystemTrayItem modelData
                implicitWidth: 16
                implicitHeight: 16
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        if (modelData.hasMenu && trayBtn.QsWindow.window) {
                            const pos = trayBtn.mapToItem(null, mouse.x, mouse.y)
                            modelData.display(trayBtn.QsWindow.window, Math.round(pos.x), Math.round(pos.y))
                        } else {
                            modelData.secondaryActivate()
                        }
                    } else if (mouse.button === Qt.MiddleButton) {
                        modelData.secondaryActivate()
                    } else {
                        modelData.activate()
                    }
                }
                IconImage {
                    anchors.fill: parent
                    source: trayBtn.modelData.icon
                }
            }
        }
    }

    Text {
        visible: Notifications.unread > 0
        text: "● " + Notifications.unread
        color: Appearance.colors.colSecondary
        font.pixelSize: 12
        font.bold: true
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Notifications.markRead()
                GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen
            }
        }
    }

    Text {
        text: Audio.muted ? "Mute" : ("Vol " + Math.round(Audio.volume * 100) + "%")
        color: Audio.muted ? Appearance.colors.colSubtext : Appearance.colors.colOnLayer1
        font.pixelSize: 12
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Audio.toggleMute()
            onWheel: wheel => {
                if (root.scrollAction === "volume") {
                    if (wheel.angleDelta.y > 0) Audio.incrementVolume()
                    else Audio.decrementVolume()
                } else if (root.scrollAction === "workspace") {
                    NiriService.action([wheel.angleDelta.y > 0 ? "focus-workspace-up" : "focus-workspace-down"])
                }
            }
        }
    }

    Text {
        visible: Battery.available
        text: (Battery.charging ? "⚡" : "") + Battery.percent + "%"
        color: Battery.percent <= 20 && !Battery.charging ? Appearance.colors.colSecondary : Appearance.colors.colOnLayer1
        font.pixelSize: 12
    }

    Text {
        id: clock
        color: Appearance.colors.colOnLayer0
        font.pixelSize: 13
        font.bold: true
        text: Qt.formatTime(new Date(), root.timeFmt)

        Timer {
            interval: root.showSeconds ? 1000 : 5000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatTime(new Date(), root.timeFmt)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: GlobalStates.dashboardOpen = !GlobalStates.dashboardOpen
        }
    }
}
