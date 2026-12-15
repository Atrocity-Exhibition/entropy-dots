pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// M3 Expressive segmented button group tile (iNiR ConfigSelectionArray + SelectionGroupButton).
Rectangle {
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
    property bool tileTop: true
    property bool tileBottom: true
    // Standalone mode skips wrapping tile plate (used inside Home HeroTiles)
    property bool embedded: false

    signal chosen(string value)

    readonly property int outerRadius: Math.min(20, Math.round(20 * Appearance.roundingScale))
    readonly property int innerRadius: Math.min(outerRadius, Math.max(2, Math.round(4 * Appearance.roundingScale)))
    readonly property color controlBg: Appearance.darkMode
        ? Appearance.colors.colSurfaceBright
        : Appearance.colors.colSurfaceContainerHighest

    Layout.fillWidth: true
    implicitHeight: embedded ? col.implicitHeight : Math.max(48, col.implicitHeight + 22)
    color: embedded ? "transparent" : Appearance.colors.colSurfaceContainerHigh
    topLeftRadius: embedded ? 0 : (tileTop ? outerRadius : innerRadius)
    topRightRadius: topLeftRadius
    bottomLeftRadius: embedded ? 0 : (tileBottom ? outerRadius : innerRadius)
    bottomRightRadius: bottomLeftRadius

    ColumnLayout {
        id: col
        anchors {
            fill: parent
            leftMargin: root.embedded ? 0 : 16
            rightMargin: root.embedded ? 0 : 16
            topMargin: root.embedded ? 0 : 11
            bottomMargin: root.embedded ? 0 : 11
        }
        spacing: 8

        RowLayout {
            visible: root.label.length > 0 || root.description.length > 0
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
                    visible: root.label.length > 0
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
        }

        Flow {
            id: segFlow
            Layout.fillWidth: true
            spacing: 2

            Repeater {
                id: optRepeater
                model: root.choices
                delegate: Rectangle {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property string val: typeof modelData === "string" ? modelData : String(modelData.id ?? "")
                    readonly property string txt: typeof modelData === "string" ? modelData : String(modelData.label ?? val)
                    readonly property string ico: typeof modelData === "string" ? "" : String(modelData.icon ?? "")
                    readonly property bool selected: root.selectedValue === val
                    property bool leftmost: index === 0
                    property bool rightmost: index === root.choices.length - 1

                    function syncRowEdges(): void {
                        const prev = index > 0 ? optRepeater.itemAt(index - 1) : null
                        const startsRow = index === 0 || (prev !== null && prev.y !== btn.y)
                        btn.leftmost = startsRow
                        btn.rightmost = index === root.choices.length - 1
                        if (prev && "rightmost" in prev)
                            prev.rightmost = startsRow
                    }

                    Component.onCompleted: Qt.callLater(syncRowEdges)
                    onYChanged: Qt.callLater(syncRowEdges)

                    readonly property real innerJoint: Math.max(2, Math.round(4 * Appearance.roundingScale))
                    readonly property real leftR: (selected || leftmost) ? height / 2 : innerJoint
                    readonly property real rightR: (selected || rightmost) ? height / 2 : innerJoint

                    height: Math.round(30 * Appearance.uiScale)
                    implicitWidth: Math.min(btnRow.implicitWidth + 22, root.width - (root.embedded ? 0 : 32))
                    topLeftRadius: leftR
                    bottomLeftRadius: leftR
                    topRightRadius: rightR
                    bottomRightRadius: rightR
                    color: selected
                        ? Appearance.colors.colPrimary
                        : (btnMouse.containsMouse ? Appearance._mix(Appearance.colors.colOnSurface, root.controlBg, 0.08) : root.controlBg)

                    Behavior on topLeftRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on bottomLeftRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on topRightRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on bottomRightRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 120 } }

                    RowLayout {
                        id: btnRow
                        anchors.centerIn: parent
                        spacing: (btn.ico.length > 0 && btn.txt.length > 0) ? 5 : 0

                        MaterialSymbol {
                            visible: btn.ico.length > 0
                            text: btn.ico
                            iconSize: 16
                            color: btn.selected ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSurfaceVariant
                        }
                        Text {
                            visible: btn.txt.length > 0
                            text: btn.txt
                            font.family: Appearance.fontFamily
                            font.pixelSize: 12
                            font.weight: btn.selected ? Font.Medium : Font.Normal
                            color: btn.selected ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSurfaceVariant
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: btnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.configKey.length > 0) Config.setValue(root.configKey, btn.val)
                            root.chosen(btn.val)
                        }
                    }
                }
            }
        }
    }
}
