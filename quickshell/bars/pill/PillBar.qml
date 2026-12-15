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

        Scope {
            id: mon
            required property ShellScreen modelData
            property bool pinned: false
            property bool hovered: false
            readonly property bool expanded: pinned || hovered

            // Reserve strip so tiled windows sit below the rest pill
            PanelWindow {
                screen: mon.modelData
                visible: GlobalStates.barOpen
                anchors { top: true; left: true; right: true }
                implicitHeight: 1
                exclusiveZone: 44
                color: "transparent"
                WlrLayershell.namespace: "quickshell:entropy-pill-reserve"
                WlrLayershell.layer: WlrLayer.Background
                mask: Region {}
            }

            // Morphing top-center pill
            PanelWindow {
                id: pillWin
                screen: mon.modelData
                visible: GlobalStates.barOpen
                anchors { top: true }
                margins { top: 8 }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "quickshell:entropy-pill"
                WlrLayershell.layer: WlrLayer.Top

                implicitWidth: mon.expanded ? Math.max(460, expandedContent.implicitWidth + 32) : Math.max(220, compactContent.implicitWidth + 28)
                implicitHeight: mon.expanded ? 76 : 36

                Behavior on implicitWidth {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                Behavior on implicitHeight {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: mon.expanded ? Appearance.rounding.large : Appearance.rounding.full
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: mon.pinned ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                    clip: true

                    HoverHandler {
                        onHoveredChanged: mon.hovered = hovered
                    }

                    // Compact rest state
                    RowLayout {
                        id: compactContent
                        visible: !mon.expanded
                        anchors.centerIn: parent
                        spacing: 10

                        WorkspacesStrip { screenName: mon.modelData.name; compact: true }
                        MediaChip { maxWidth: 140 }
                        StatusCluster { showTray: false; compact: true }
                    }

                    // Expanded pill drawer
                    ColumnLayout {
                        id: expandedContent
                        visible: mon.expanded
                        anchors {
                            fill: parent
                            margins: 12
                        }
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            WorkspacesStrip { screenName: mon.modelData.name }
                            MediaChip { maxWidth: 220 }
                            Item { Layout.fillWidth: true }
                            StatusCluster {}
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: [
                                    { label: "Orbit", action: () => GlobalStates.toggleOrbit() },
                                    { label: "Left", action: () => { GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen } },
                                    { label: "Right", action: () => { GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen } },
                                    { label: "DND", action: () => { Notifications.silent = !Notifications.silent } },
                                    { label: Appearance.darkMode ? "Light" : "Dark", action: () => ThemeService.setDarkMode(!Appearance.darkMode) },
                                    { label: mon.pinned ? "Unpin" : "Pin", action: () => { mon.pinned = !mon.pinned } }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    height: 24
                                    implicitWidth: btnTxt.implicitWidth + 16
                                    radius: Appearance.rounding.full
                                    color: Appearance.colors.colLayer2

                                    Text {
                                        id: btnTxt
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 11
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: modelData.action()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
