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
    readonly property int barHeight: Config.options?.bar?.height ?? 38
    readonly property bool autoHide: Config.options?.bar?.autoHide ?? false

    Variants {
        model: Quickshell.screens.filter(s => Config.matchesScreen(Config.options?.bar?.screens, s.name))

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            property bool hovered: false
            readonly property bool shown: GlobalStates.barOpen && (!root.autoHide || hovered)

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

            implicitHeight: win.shown ? (root.island ? root.barHeight + 2 : root.barHeight) : (root.autoHide && GlobalStates.barOpen ? 4 : 0)
            exclusiveZone: root.autoHide ? 0 : (root.island ? root.barHeight + 10 : root.barHeight)
            visible: GlobalStates.barOpen
            color: root.island ? "transparent" : Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity)
            WlrLayershell.namespace: "quickshell:entropy-bar-ii"
            WlrLayershell.layer: WlrLayer.Top

            HoverHandler { onHoveredChanged: win.hovered = hovered }

            Rectangle {
                visible: !root.island && win.shown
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
                visible: win.shown
                anchors.fill: parent
                anchors.leftMargin: root.island ? 0 : 12
                anchors.rightMargin: root.island ? 0 : 12
                spacing: 8

                Rectangle {
                    implicitWidth: leftRow.implicitWidth + (root.island ? 20 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity) : "transparent"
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

                Rectangle {
                    visible: MprisService.title.length > 0 || (Config.options?.bar?.media?.alwaysVisible ?? false)
                    implicitWidth: mediaChip.implicitWidth + (root.island ? 12 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity) : "transparent"
                    border.width: root.island ? 1 : 0
                    border.color: Appearance.colors.colLayer0Border

                    MediaChip {
                        id: mediaChip
                        anchors.centerIn: parent
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: rightRow.implicitWidth + (root.island ? 20 : 0)
                    implicitHeight: parent.height
                    radius: root.island ? Appearance.rounding.full : 0
                    color: root.island ? Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity) : "transparent"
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
