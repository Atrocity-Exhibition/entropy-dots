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

    readonly property int outerRadius: Math.min(20, Math.round(20 * Appearance.roundingScale))
    readonly property int innerRadius: Math.min(outerRadius, Math.max(2, Math.round(4 * Appearance.roundingScale)))

    Layout.fillWidth: true
    implicitHeight: Math.max(48, row.implicitHeight + 20)
    color: Appearance.colors.colSurfaceContainerHigh
    topLeftRadius: tileTop ? outerRadius : innerRadius
    topRightRadius: topLeftRadius
    bottomLeftRadius: tileBottom ? outerRadius : innerRadius
    bottomRightRadius: bottomLeftRadius

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 16; rightMargin: 16; topMargin: 10; bottomMargin: 10 }
        spacing: 16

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
