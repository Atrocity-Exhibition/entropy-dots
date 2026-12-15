pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.core

ColumnLayout {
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

    signal changed(real nextValue)

    Layout.fillWidth: true
    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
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

        Text {
            text: (Number.isInteger(root.stepSize) ? Math.round(slider.value) : slider.value.toFixed(2)) + root.unit
            color: Appearance.colors.colPrimary
            font.pixelSize: 12
            font.bold: true
        }
    }

    Slider {
        id: slider
        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
        from: root.from
        to: root.to
        stepSize: root.stepSize
        value: root.value
        onMoved: {
            if (root.configKey.length > 0) Config.setValue(root.configKey, value)
            root.changed(value)
        }

        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: slider.availableWidth
            height: 6
            radius: 3
            color: Appearance.colors.colLayer2

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: 3
                color: Appearance.colors.colPrimary
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 16
            height: 16
            radius: 8
            color: Appearance.colors.colPrimary
            border.width: 2
            border.color: Appearance.colors.colLayer0
        }
    }
}
