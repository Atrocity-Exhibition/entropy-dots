pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// iNiR Classic Settings section card: single bordered card (colLayer1) with accent icon header and plain rows inside.
Rectangle {
    id: root

    property string title: ""
    property string icon: ""
    property string description: ""
    default property alias content: bodyCol.data

    Layout.fillWidth: true
    implicitHeight: outerCol.implicitHeight + 16
    radius: Appearance.rounding.normal
    color: Appearance.colors.colLayer1
    border.width: 1
    border.color: Appearance.colors.colLayer0Border

    ColumnLayout {
        id: outerCol
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
        spacing: 4

        RowLayout {
            visible: root.title.length > 0
            Layout.fillWidth: true
            Layout.leftMargin: 10
            Layout.rightMargin: 10
            Layout.topMargin: 4
            Layout.bottomMargin: 2
            spacing: 10

            MaterialSymbol {
                visible: root.icon.length > 0
                text: root.icon
                iconSize: 18
                color: Appearance.colors.colPrimary
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: root.title
                    font.family: Appearance.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnSecondaryContainer
                    wrapMode: Text.WordWrap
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
        }

        ColumnLayout {
            id: bodyCol
            Layout.fillWidth: true
            spacing: 2
        }
    }
}
