pragma ComponentBehavior: Bound

import QtQuick
import qs.core
import qs.services

Rectangle {
    id: root
    property int maxWidth: Config.options?.bar?.media?.maxWidth ?? 220
    readonly property bool alwaysVisible: Config.options?.bar?.media?.alwaysVisible ?? false
    visible: alwaysVisible || MprisService.title.length > 0
    implicitWidth: Math.min(maxWidth, label.implicitWidth + 20)
    implicitHeight: 24
    radius: Appearance.rounding.full
    color: Appearance.colors.colLayer2

    Text {
        id: label
        anchors {
            verticalCenter: parent.verticalCenter
            left: parent.left
            right: parent.right
            leftMargin: 10
            rightMargin: 10
        }
        elide: Text.ElideRight
        color: MprisService.playing ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
        font.pixelSize: 12
        text: MprisService.title.length > 0
            ? ((MprisService.playing ? "▶ " : "⏸ ") + MprisService.title)
            : "No media"
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) MprisService.next()
            else if (mouse.button === Qt.MiddleButton) MprisService.previous()
            else MprisService.togglePlaying()
        }
    }
}
