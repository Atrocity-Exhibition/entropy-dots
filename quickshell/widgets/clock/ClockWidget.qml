pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    implicitWidth: col.implicitWidth + 36
    implicitHeight: col.implicitHeight + 24
    radius: Appearance.rounding.large
    color: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, 0.72)
    border.width: 1
    border.color: Appearance.colors.colLayer0Border

    property date now: new Date()
    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.now = new Date()
    }

    ColumnLayout {
        id: col
        anchors.centerIn: parent
        spacing: 2

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(root.now, "hh:mm")
            color: Appearance.colors.colOnLayer0
            font.pixelSize: 44
            font.bold: true
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(root.now, "dddd, MMM d")
            color: Appearance.colors.colPrimary
            font.pixelSize: 13
            font.bold: true
        }
    }
}
