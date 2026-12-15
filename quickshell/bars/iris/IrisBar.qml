pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.bars.common

Scope {
    id: root

    readonly property bool hoverExpand: Config.options?.bar?.iris?.hoverExpand ?? true
    readonly property string shape: Config.options?.bar?.iris?.shape ?? "auto"
    readonly property int notchRadius: shape === "square" ? 4 : (shape === "round" ? 24 : Appearance.rounding.large)

    Variants {
        model: Quickshell.screens.filter(s => Config.matchesScreen(Config.options?.bar?.screens, s.name))

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            visible: GlobalStates.barOpen

            property bool hovered: false
            property bool pinned: false
            readonly property bool expanded: (root.hoverExpand && hovered) || pinned

            anchors { top: true }
            color: "transparent"
            exclusiveZone: (Config.options?.bar?.autoHide ?? false) ? 0 : 32
            WlrLayershell.namespace: "quickshell:entropy-bar-iris"
            WlrLayershell.layer: WlrLayer.Top

            implicitWidth: expanded ? Math.max(520, expandedRow.implicitWidth + 36) : Math.max(280, restRow.implicitWidth + 32)
            implicitHeight: expanded ? 56 : 32

            Behavior on implicitWidth {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: Appearance.animDuration(180); easing.type: Easing.OutCubic }
            }
            Behavior on implicitHeight {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: Appearance.animDuration(180); easing.type: Easing.OutCubic }
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(Appearance.colors.colLayer0.r, Appearance.colors.colLayer0.g, Appearance.colors.colLayer0.b, Appearance.surfaceOpacity)
                bottomLeftRadius: root.notchRadius
                bottomRightRadius: root.notchRadius
                topLeftRadius: 0
                topRightRadius: 0
                border.width: 1
                border.color: win.pinned ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                clip: true

                HoverHandler { onHoveredChanged: win.hovered = hovered }

                Rectangle {
                    anchors { top: parent.top; left: parent.left; right: parent.right }
                    height: 1
                    color: Appearance.colors.colLayer0
                }

                RowLayout {
                    id: restRow
                    visible: !win.expanded
                    anchors.centerIn: parent
                    spacing: 10

                    WorkspacesStrip { screenName: win.modelData.name; compact: true }
                    MediaChip { maxWidth: 140 }
                    StatusCluster { showTray: false; compact: true }
                }

                RowLayout {
                    id: expandedRow
                    visible: win.expanded
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    spacing: 12

                    Text {
                        text: "◈"
                        color: Appearance.colors.colPrimary
                        font.pixelSize: 15
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen
                        }
                    }

                    WorkspacesStrip { screenName: win.modelData.name }
                    MediaChip {}
                    Item { Layout.fillWidth: true }
                    StatusCluster {}

                    Text {
                        text: win.pinned ? "●" : "○"
                        color: Appearance.colors.colSubtext
                        font.pixelSize: 12
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.pinned = !win.pinned
                        }
                    }
                }
            }
        }
    }
}
