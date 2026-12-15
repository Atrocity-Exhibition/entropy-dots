pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string configKey: ""
    property bool defaultValue: false
    property bool checked: configKey.length > 0
        ? Boolean(Config.getValue(configKey, defaultValue))
        : defaultValue

    signal toggled(bool value)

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
            color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                text: root.label
                color: Appearance.colors.colOnLayer1
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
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
            width: 44
            height: 24
            radius: 12
            color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colLayer2
            border.width: root.checked ? 0 : 1
            border.color: Appearance.colors.colLayer0Border

            Rectangle {
                width: 18
                height: 18
                radius: 9
                anchors.verticalCenter: parent.verticalCenter
                x: root.checked ? parent.width - width - 3 : 3
                color: root.checked ? Appearance.colors.colLayer0 : Appearance.colors.colSubtext

                Behavior on x {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const next = !root.checked
            if (root.configKey.length > 0) Config.setValue(root.configKey, next)
            root.toggled(next)
        }
    }
}
