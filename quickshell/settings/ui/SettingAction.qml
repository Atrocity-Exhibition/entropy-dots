pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// M3 Expressive action tile with pill button.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string buttonText: "Open"
    property bool accent: false
    property bool tileTop: true
    property bool tileBottom: true

    signal activated()

    readonly property int outerRadius: Math.min(20, Math.round(20 * Appearance.roundingScale))
    readonly property int innerRadius: Math.min(outerRadius, Math.max(2, Math.round(4 * Appearance.roundingScale)))
    readonly property color baseColor: Appearance.colors.colSurfaceContainerHigh
    readonly property color controlBg: Appearance.darkMode
        ? Appearance.colors.colSurfaceBright
        : Appearance.colors.colSurfaceContainerHighest

    Layout.fillWidth: true
    implicitHeight: Math.max(48, row.implicitHeight + 20)
    topLeftRadius: tileTop ? outerRadius : innerRadius
    topRightRadius: topLeftRadius
    bottomLeftRadius: tileBottom ? outerRadius : innerRadius
    bottomRightRadius: bottomLeftRadius
    color: rowMouse.pressed
        ? Appearance._mix(Appearance.colors.colOnSurface, baseColor, 0.12)
        : (rowMouse.containsMouse ? Appearance._mix(Appearance.colors.colOnSurface, baseColor, 0.08) : baseColor)

    Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 120 } }

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 16; rightMargin: 16; topMargin: 10; bottomMargin: 10 }
        spacing: 16

        MaterialSymbol {
            visible: root.icon.length > 0
            text: root.icon
            iconSize: 20
            color: root.accent ? Appearance.colors.colPrimary : Appearance.colors.colOnSurfaceVariant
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

        Rectangle {
            height: 32
            implicitWidth: btnTxt.implicitWidth + 24
            radius: 16
            color: root.accent ? Appearance.colors.colPrimaryContainer : root.controlBg

            Text {
                id: btnTxt
                anchors.centerIn: parent
                text: root.buttonText
                font.family: Appearance.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.accent ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnSurface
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
