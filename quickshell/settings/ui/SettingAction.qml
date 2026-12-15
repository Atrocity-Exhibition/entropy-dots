pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string buttonText: "Open"
    property bool accent: false

    signal activated()

    Layout.fillWidth: true
    implicitHeight: Math.max(46, row.implicitHeight + 12)
    radius: Appearance.rounding.normal
    color: rowMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
        spacing: 12

        MaterialSymbol {
            visible: root.icon.length > 0
            text: root.icon
            iconSize: 18
            color: root.accent ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                text: root.label
                color: Appearance.colors.colOnLayer1
                font.pixelSize: 13
                font.bold: true
            }
            Text {
                visible: root.description.length > 0
                text: root.description
                color: Appearance.colors.colSubtext
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Rectangle {
            height: 30
            implicitWidth: btnTxt.implicitWidth + 20
            radius: Appearance.rounding.full
            color: root.accent ? Appearance.colors.colPrimary : Appearance.colors.colLayer2

            Text {
                id: btnTxt
                anchors.centerIn: parent
                text: root.buttonText
                color: root.accent ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                font.pixelSize: 12
                font.bold: root.accent
            }
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
