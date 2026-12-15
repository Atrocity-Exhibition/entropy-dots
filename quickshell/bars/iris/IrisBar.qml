pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
import qs.bars.common

Scope {
    id: root

    readonly property var screenFilter: Config.options?.bar?.screens ?? []

    Variants {
        model: Quickshell.screens.filter(s => root.screenFilter.length === 0 || root.screenFilter.includes(s.name))

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            visible: GlobalStates.barOpen

            property bool hovered: false
            property bool pinned: false
            readonly property bool expanded: hovered || pinned

            anchors { top: true }
            color: "transparent"
            exclusiveZone: 32
            WlrLayershell.namespace: "quickshell:entropy-bar-iris"
            WlrLayershell.layer: WlrLayer.Top

            implicitWidth: expanded ? Math.max(520, expandedRow.implicitWidth + 36) : Math.max(280, restRow.implicitWidth + 32)
            implicitHeight: expanded ? 56 : 32

            Behavior on implicitWidth {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
            Behavior on implicitHeight {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            // Notch surface: flat top edge fused to screen edge, rounded bottom corners
            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colLayer0
                bottomLeftRadius: Appearance.rounding.large
                bottomRightRadius: Appearance.rounding.large
                topLeftRadius: 0
                topRightRadius: 0
                border.width: 1
                border.color: win.pinned ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                clip: true

                HoverHandler {
                    onHoveredChanged: win.hovered = hovered
                }

                // Cover the top border line so the notch fuses cleanly with the monitor edge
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
                    anchors {
                        fill: parent
                        leftMargin: 18
                        rightMargin: 18
                    }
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
                    MediaChip { maxWidth: 200 }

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
