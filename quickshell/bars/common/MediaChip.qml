pragma ComponentBehavior: Bound

import QtQuick
import qs.core
import qs.services

Rectangle {
    id: root
    property int maxWidth: 200
    visible: Mpris.title.length > 0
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
        color: Mpris.playing ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
        font.pixelSize: 12
        text: (Mpris.playing ? "▶ " : "⏸ ") + Mpris.title
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) Mpris.next()
            else if (mouse.button === Qt.MiddleButton) Mpris.previous()
            else Mpris.togglePlaying()
        }
    }
}
