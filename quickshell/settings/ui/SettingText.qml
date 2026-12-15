pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// M3 Expressive text-input tile.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string placeholder: ""
    property string configKey: ""
    property string defaultValue: ""
    property string textValue: configKey.length > 0
        ? String(Config.getValue(configKey, defaultValue))
        : defaultValue
    property bool tileTop: true
    property bool tileBottom: true

    signal committed(string value)

    readonly property color controlBg: Appearance.darkMode
        ? Appearance.colors.colSurfaceBright
        : Appearance.colors.colSurfaceContainerHighest

    Layout.fillWidth: true
    implicitHeight: Math.max(44, col.implicitHeight + 16)
    color: "transparent"
    radius: Appearance.rounding.small

    ColumnLayout {
        id: col
        anchors { fill: parent; leftMargin: 12; rightMargin: 12; topMargin: 8; bottomMargin: 8 }
        spacing: 8

        RowLayout {
            spacing: 12
            MaterialSymbol {
                visible: root.icon.length > 0
                text: root.icon
                iconSize: 20
                color: Appearance.colors.colOnSurfaceVariant
            }
            Text {
                text: root.label
                font.family: Appearance.fontFamily
                font.pixelSize: 13
                color: Appearance.colors.colOnSurface
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 38
            radius: 19
            color: root.controlBg
            border.width: input.activeFocus ? 2 : 0
            border.color: Appearance.colors.colPrimary

            TextInput {
                id: input
                anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                verticalAlignment: TextInput.AlignVCenter
                color: Appearance.colors.colOnSurface
                font.family: Appearance.fontFamily
                font.pixelSize: 13
                clip: true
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
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 16 }
                visible: input.text.length === 0 && root.placeholder.length > 0
                text: root.placeholder
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Appearance.fontFamily
                font.pixelSize: 12
            }
        }
    }
}
