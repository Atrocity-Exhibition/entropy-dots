pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string configKey: ""
    property string defaultValue: ""
    // Array of strings OR { id, label, icon? }
    property var choices: []
    property string selectedValue: configKey.length > 0
        ? String(Config.getValue(configKey, defaultValue))
        : defaultValue

    signal chosen(string value)

    Layout.fillWidth: true
    Layout.leftMargin: 10
    Layout.rightMargin: 10
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        MaterialSymbol {
            visible: root.icon.length > 0
            text: root.icon
            iconSize: 18
            color: Appearance.colors.colSubtext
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
            }
        }
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: root.choices
            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property string val: typeof modelData === "string" ? modelData : String(modelData.id ?? "")
                readonly property string txt: typeof modelData === "string" ? modelData : String(modelData.label ?? val)
                readonly property string ico: typeof modelData === "string" ? "" : String(modelData.icon ?? "")
                readonly property bool selected: root.selectedValue === val

                height: 32
                implicitWidth: chipRow.implicitWidth + 20
                radius: Appearance.rounding.full
                color: selected ? Appearance.colors.colPrimary : Appearance.colors.colLayer2
                border.width: selected ? 0 : 1
                border.color: Appearance.colors.colLayer0Border

                RowLayout {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6

                    MaterialSymbol {
                        visible: chip.ico.length > 0
                        text: chip.ico
                        iconSize: 15
                        color: chip.selected ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                    }
                    Text {
                        text: chip.txt
                        color: chip.selected ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                        font.pixelSize: 12
                        font.bold: chip.selected
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.configKey.length > 0) Config.setValue(root.configKey, chip.val)
                        root.chosen(chip.val)
                    }
                }
            }
        }
    }
}
