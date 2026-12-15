pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root

    property string icon: ""
    property string label: ""
    property string placeholder: ""
    property string configKey: ""
    property string defaultValue: ""
    property string textValue: configKey.length > 0
        ? String(Config.getValue(configKey, defaultValue))
        : defaultValue

    signal committed(string value)

    Layout.fillWidth: true
    Layout.leftMargin: 10
    Layout.rightMargin: 10
    spacing: 6

    RowLayout {
        spacing: 8
        MaterialSymbol {
            visible: root.icon.length > 0
            text: root.icon
            iconSize: 18
            color: Appearance.colors.colSubtext
        }
        Text {
            text: root.label
            color: Appearance.colors.colOnLayer1
            font.pixelSize: 13
            font.bold: true
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 38
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer2
        border.width: 1
        border.color: input.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border

        TextInput {
            id: input
            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
            verticalAlignment: TextInput.AlignVCenter
            color: Appearance.colors.colOnLayer1
            font.pixelSize: 13
            text: root.textValue
            onAccepted: {
                if (root.configKey.length > 0) Config.setValue(root.configKey, text)
                root.committed(text)
            }
            onActiveFocusChanged: {
                if (!activeFocus && text !== root.textValue) {
                    if (root.configKey.length > 0) Config.setValue(root.configKey, text)
                    root.committed(text)
                }
            }
        }

        Text {
            anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 12 }
            visible: input.text.length === 0 && root.placeholder.length > 0
            text: root.placeholder
            color: Appearance.colors.colSubtext
            font.pixelSize: 12
        }
    }
}
