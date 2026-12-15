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

    readonly property int restWidth: Config.options?.bar?.pill?.restWidth ?? 220
    readonly property int restHeight: Config.options?.bar?.pill?.restHeight ?? 36
    readonly property int expandedHeight: Config.options?.bar?.pill?.expandedHeight ?? 76

    Variants {
        model: Quickshell.screens.filter(s => Config.matchesScreen(Config.options?.bar?.screens, s.name))

        Scope {
            id: mon
            required property ShellScreen modelData
            property bool pinned: false
            property bool hovered: false
            readonly property bool expanded: pinned || hovered

            PanelWindow {
                screen: mon.modelData
                visible: GlobalStates.barOpen && !(Config.options?.bar?.autoHide ?? false)
                anchors { top: true; left: true; right: true }
                implicitHeight: 1
                exclusiveZone: root.restHeight + 8
                color: "transparent"
                WlrLayershell.namespace: "quickshell:entropy-pill-reserve"
                WlrLayershell.layer: WlrLayer.Background
                mask: Region {}
            }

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

                implicitWidth: mon.expanded ? Math.max(460, expandedContent.implicitWidth + 32) : Math.max(root.restWidth, compactContent.implicitWidth + 28)
                implicitHeight: mon.expanded ? root.expandedHeight : root.restHeight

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
                    radius: mon.expanded ? Appearance.rounding.large : Appearance.rounding.full
                    color: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity)
                    border.width: 1
                    border.color: mon.pinned ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                    clip: true

                    HoverHandler { onHoveredChanged: mon.hovered = hovered }

                    RowLayout {
                        id: compactContent
                        visible: !mon.expanded
                        anchors.centerIn: parent
                        spacing: 10

                        WorkspacesStrip { screenName: mon.modelData.name; compact: true }
                        MediaChip { maxWidth: 140 }
                        StatusCluster { showTray: false; compact: true }
                    }

                    ColumnLayout {
                        id: expandedContent
                        visible: mon.expanded
                        anchors { fill: parent; margins: 12 }
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            WorkspacesStrip { screenName: mon.modelData.name }
                            MediaChip {}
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
