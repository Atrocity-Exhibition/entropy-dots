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

    readonly property bool island: (Config.options?.bar?.style ?? "classic") === "island"
    readonly property string position: (Config.options?.bar?.position ?? "top") === "bottom" ? "bottom" : "top"
    readonly property var screenFilter: Config.options?.bar?.screens ?? []

    Variants {
        model: Quickshell.screens.filter(s => root.screenFilter.length === 0 || root.screenFilter.includes(s.name))

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            visible: GlobalStates.barOpen

            anchors {
                top: root.position === "top"
                bottom: root.position === "bottom"
                left: true
                right: true
            }
            margins {
                top: root.island && root.position === "top" ? 8 : 0
                bottom: root.island && root.position === "bottom" ? 8 : 0
                left: root.island ? 10 : 0
                right: root.island ? 10 : 0
            }

            implicitHeight: root.island ? 40 : 38
            exclusiveZone: root.island ? 48 : 38
            color: root.island ? "transparent" : Appearance.colors.colLayer1
            WlrLayershell.namespace: "quickshell:entropy-bar-ii"
            WlrLayershell.layer: WlrLayer.Top

            // Bottom hairline for classic bar
            Rectangle {
                visible: !root.island
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: root.position === "top" ? parent.bottom : undefined
                    top: root.position === "bottom" ? parent.top : undefined
                }
                height: 1
                color: Appearance.colors.colLayer0Border
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.island ? 0 : 12
                anchors.rightMargin: root.island ? 0 : 12
                spacing: 8

                // Left capsule / group
                Rectangle {
                    implicitWidth: leftRow.implicitWidth + (root.island ? 20 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Appearance.colors.colLayer1 : "transparent"
                    border.width: root.island ? 1 : 0
                    border.color: Appearance.colors.colLayer0Border

                    RowLayout {
                        id: leftRow
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            text: "◈"
                            color: Appearance.colors.colPrimary
                            font.pixelSize: 16
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen
                            }
                        }

                        WorkspacesStrip { screenName: win.modelData.name }

                        Text {
                            visible: !root.island && (NiriService.activeWindow?.title ?? "").length > 0
                            text: NiriService.activeWindow?.title ?? ""
                            color: Appearance.colors.colSubtext
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.maximumWidth: 260
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // Center capsule (Media)
                Rectangle {
                    visible: Mpris.title.length > 0
                    implicitWidth: mediaChip.implicitWidth + (root.island ? 12 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Appearance.colors.colLayer1 : "transparent"
                    border.width: root.island ? 1 : 0
                    border.color: Appearance.colors.colLayer0Border

                    MediaChip {
                        id: mediaChip
                        anchors.centerIn: parent
                    }
                }

                Item { Layout.fillWidth: true }

                // Right capsule / group
                Rectangle {
                    implicitWidth: rightRow.implicitWidth + (root.island ? 20 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Appearance.colors.colLayer1 : "transparent"
                    border.width: root.island ? 1 : 0
                    border.color: Appearance.colors.colLayer0Border

                    RowLayout {
                        id: rightRow
                        anchors.centerIn: parent
                        spacing: 10

                        StatusCluster {}

                        Text {
                            text: "☰"
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 14
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen
                            }
                        }
                    }
                }
            }
        }
    }
}
