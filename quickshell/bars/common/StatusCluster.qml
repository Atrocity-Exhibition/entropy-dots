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
    property bool showTray: true
    property bool compact: false
    spacing: compact ? 8 : 12

    RowLayout {
        visible: root.showTray && SystemTray.items.values.length > 0
        spacing: 6
        Repeater {
            model: SystemTray.items
            delegate: MouseArea {
                required property SystemTrayItem modelData
                implicitWidth: 16
                implicitHeight: 16
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) modelData.secondaryActivate()
                    else modelData.activate()
                }
                IconImage {
                    anchors.fill: parent
                    source: modelData.icon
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
                if (wheel.angleDelta.y > 0) Audio.incrementVolume(0.05)
                else Audio.decrementVolume(0.05)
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
        text: Qt.formatTime(new Date(), "hh:mm")

        Timer {
            interval: 5000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatTime(new Date(), "hh:mm")
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: GlobalStates.dashboardOpen = !GlobalStates.dashboardOpen
        }
    }
}
