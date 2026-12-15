pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    property string title: ""
    property string icon: ""
    property string description: ""
    default property alias content: bodyCol.data

    Layout.fillWidth: true
    implicitHeight: outerCol.implicitHeight + 28
    radius: Appearance.rounding.large
    color: Appearance.colors.colLayer1
    border.width: 1
    border.color: Appearance.colors.colLayer0Border

    ColumnLayout {
        id: outerCol
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 14
        }
        spacing: 12

        RowLayout {
            visible: root.title.length > 0
            Layout.fillWidth: true
            spacing: 10

            MaterialSymbol {
                visible: root.icon.length > 0
                text: root.icon
                iconSize: 20
                color: Appearance.colors.colPrimary
                fill: 1
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: root.title
                    color: Appearance.colors.colOnLayer0
                    font.pixelSize: 15
                    font.bold: true
                }
                Text {
                    visible: root.description.length > 0
                    text: root.description
                    color: Appearance.colors.colSubtext
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }

        ColumnLayout {
            id: bodyCol
            Layout.fillWidth: true
            spacing: 10
        }
    }
}
