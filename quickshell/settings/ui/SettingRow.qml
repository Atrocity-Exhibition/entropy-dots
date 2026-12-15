pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// Read-only key/value or label/description row inside a SectionCard segmented tile run.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string valueText: ""
    property bool tileTop: true
    property bool tileBottom: true

    Layout.fillWidth: true
    implicitHeight: Math.max(40, row.implicitHeight + 14)
    color: "transparent"
    radius: Appearance.rounding.small

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 12; rightMargin: 12; topMargin: 7; bottomMargin: 7 }
        spacing: 12

        MaterialSymbol {
            visible: root.icon.length > 0
            text: root.icon
            iconSize: 20
            color: Appearance.colors.colOnSurfaceVariant
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                text: root.label
                font.family: Appearance.fontFamily
                font.pixelSize: 13
                color: Appearance.colors.colOnSurface
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                visible: root.description.length > 0
                text: root.description
                font.family: Appearance.fontFamily
                font.pixelSize: 12
                color: Appearance.colors.colOnSurfaceVariant
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Text {
            visible: root.valueText.length > 0
            text: root.valueText
            font.family: Appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Appearance.colors.colOnSurfaceVariant
        }
    }
}
