pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string description: ""
    property string configKey: ""
    property bool defaultValue: false
    property bool checked: configKey.length > 0
        ? Boolean(Config.getValue(configKey, defaultValue))
        : defaultValue
    property bool tileTop: true
    property bool tileBottom: true

    signal toggled(bool value)

    readonly property int outerRadius: Math.min(20, Math.round(20 * Appearance.roundingScale))
    readonly property int innerRadius: Math.min(outerRadius, Math.max(2, Math.round(4 * Appearance.roundingScale)))
    readonly property color baseColor: Appearance.colors.colSurfaceContainerHigh
    readonly property color hoverColor: Appearance._mix(Appearance.colors.colOnSurface, baseColor, 0.08)

    Layout.fillWidth: true
    implicitHeight: Math.max(48, row.implicitHeight + 20)
    topLeftRadius: tileTop ? outerRadius : innerRadius
    topRightRadius: topLeftRadius
    bottomLeftRadius: tileBottom ? outerRadius : innerRadius
    bottomRightRadius: bottomLeftRadius
    clip: true
    color: rowMouse.pressed
        ? Appearance._mix(Appearance.colors.colOnSurface, baseColor, 0.12)
        : (rowMouse.containsMouse ? hoverColor : baseColor)

    Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 120 } }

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

        // Material 3 Expressive switch (52x32 scaled to 0.7 = 36x22, check/close thumb icon)
        Rectangle {
            id: track
            readonly property real sc: 0.7
            implicitWidth: Math.round(52 * sc)
            implicitHeight: Math.round(32 * sc)
            radius: implicitHeight / 2
            color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colSurfaceContainerHighest
            border.width: root.checked ? 0 : Math.max(1, Math.round(2 * sc))
            border.color: Appearance.colors.colOutline

            Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 150 } }
            Behavior on border.color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 150 } }

            Rectangle {
                id: thumb
                readonly property real thumbSize: rowMouse.pressed ? (28 * track.sc) : (24 * track.sc)
                width: thumbSize
                height: thumbSize
                radius: thumbSize / 2
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: root.checked
                    ? (rowMouse.pressed ? 22 * track.sc : 24 * track.sc)
                    : (rowMouse.pressed ? 2 * track.sc : 4 * track.sc)
                color: root.checked ? Appearance.colors.colOnPrimary : Appearance.colors.colOutline

                Behavior on anchors.leftMargin {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                }
                Behavior on width {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
                Behavior on height {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
                Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 150 } }

                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 40 * track.sc
                    height: width
                    radius: width / 2
                    color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colOnSurface
                    opacity: rowMouse.pressed ? 0.12 : (rowMouse.containsMouse ? 0.08 : 0)
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }

                MaterialSymbol {
                    anchors.centerIn: parent
                    text: "close"
                    iconSize: Math.round(thumb.width * 0.66)
                    color: Appearance.colors.colSurfaceContainerHighest
                    opacity: root.checked ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
                MaterialSymbol {
                    anchors.centerIn: parent
                    text: "check"
                    iconSize: Math.round(thumb.width * 0.72)
                    color: Appearance.colors.colPrimary
                    opacity: root.checked ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
            }
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const next = !root.checked
            if (root.configKey.length > 0) Config.setValue(root.configKey, next)
            root.toggled(next)
        }
    }
}
