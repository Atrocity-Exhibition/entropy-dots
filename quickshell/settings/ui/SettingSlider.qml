pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.core

// M3 Expressive thick-track slider with vertical pill handle inside a segmented tile.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string configKey: ""
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string unit: ""
    property real defaultValue: 0
    property real value: configKey.length > 0
        ? Number(Config.getValue(configKey, defaultValue))
        : defaultValue
    property bool tileTop: true
    property bool tileBottom: true

    signal changed(real nextValue)

    readonly property int outerRadius: Math.min(20, Math.round(20 * Appearance.roundingScale))
    readonly property int innerRadius: Math.min(outerRadius, Math.max(2, Math.round(4 * Appearance.roundingScale)))

    Layout.fillWidth: true
    implicitHeight: Math.max(54, col.implicitHeight + 20)
    color: Appearance.colors.colSurfaceContainerHigh
    topLeftRadius: tileTop ? outerRadius : innerRadius
    topRightRadius: topLeftRadius
    bottomLeftRadius: tileBottom ? outerRadius : innerRadius
    bottomRightRadius: bottomLeftRadius

    ColumnLayout {
        id: col
        anchors { fill: parent; leftMargin: 16; rightMargin: 16; topMargin: 10; bottomMargin: 10 }
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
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
                radius: 10
                implicitHeight: 22
                implicitWidth: valText.implicitWidth + 14
                color: Appearance.colors.colSecondaryContainer
                Text {
                    id: valText
                    anchors.centerIn: parent
                    text: (Number.isInteger(root.stepSize) ? Math.round(slider.value) : slider.value.toFixed(2)) + root.unit
                    color: Appearance.colors.colOnSecondaryContainer
                    font.family: Appearance.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }

        Slider {
            id: slider
            Layout.fillWidth: true
            implicitHeight: 28
            leftPadding: 4
            rightPadding: 4
            from: root.from
            to: root.to
            stepSize: root.stepSize
            value: root.value
            onMoved: {
                if (root.configKey.length > 0) Config.setValue(root.configKey, value)
                root.changed(value)
            }

            readonly property real trackWidth: 16
            readonly property real trackRadius: 6
            readonly property real cutRadius: 3
            readonly property real handleW: slider.pressed ? 2 : 3
            readonly property real handleX: Math.round(slider.visualPosition * slider.availableWidth - handleW / 2)

            background: Item {
                x: slider.leftPadding
                anchors.verticalCenter: parent.verticalCenter
                width: slider.availableWidth
                height: slider.trackWidth

                Rectangle {
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left }
                    width: Math.max(0, slider.handleX - 4)
                    height: slider.trackWidth
                    topLeftRadius: slider.trackRadius
                    bottomLeftRadius: slider.trackRadius
                    topRightRadius: slider.cutRadius
                    bottomRightRadius: slider.cutRadius
                    color: Appearance.colors.colPrimary
                }

                Rectangle {
                    anchors { verticalCenter: parent.verticalCenter; right: parent.right }
                    width: Math.max(0, slider.availableWidth - slider.handleX - slider.handleW - 4)
                    height: slider.trackWidth
                    topRightRadius: slider.trackRadius
                    bottomRightRadius: slider.trackRadius
                    topLeftRadius: slider.cutRadius
                    bottomLeftRadius: slider.cutRadius
                    color: Appearance.colors.colSecondaryContainer

                    Rectangle {
                        visible: parent.width > 10
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        width: 3
                        height: 3
                        radius: 1.5
                        color: Appearance.colors.colOnSecondaryContainer
                    }
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.handleX
                anchors.verticalCenter: parent.verticalCenter
                width: slider.handleW
                height: 26
                radius: width / 2
                color: Appearance.colors.colPrimary
                Behavior on width { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 100 } }
            }
        }
    }
}
