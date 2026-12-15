pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services

RowLayout {
    id: root
    property string screenName: ""
    property bool compact: false
    spacing: compact ? 4 : 6

    readonly property var outputWorkspaces: NiriService.workspaces.filter(
        ws => !root.screenName || !ws.output || ws.output === root.screenName
    )

    Repeater {
        model: root.outputWorkspaces
        delegate: Rectangle {
            id: pill
            required property var modelData
            readonly property bool focused: modelData.is_focused ?? false
            readonly property bool active: modelData.is_active ?? false
            readonly property bool occupied: modelData.active_window_id !== null && modelData.active_window_id !== undefined

            implicitWidth: focused ? (root.compact ? 24 : 28) : (root.compact ? 16 : 22)
            implicitHeight: root.compact ? 18 : 22
            radius: Appearance.rounding.full
            color: focused
                ? Appearance.colors.colPrimary
                : (active || occupied) ? Appearance.colors.colLayer2 : Appearance.colors.colLayer1
            border.width: focused ? 0 : 1
            border.color: Appearance.colors.colLayer0Border

            Behavior on implicitWidth {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }

            Text {
                anchors.centerIn: parent
                text: String(pill.modelData.idx ?? "")
                color: pill.focused ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                font.pixelSize: root.compact ? 10 : 11
                font.bold: pill.focused
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: NiriService.focusWorkspace(pill.modelData.idx)
            }
        }
    }
}
