pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    readonly property bool enabled: Config.options?.workspaceStrip?.enable ?? false
    readonly property string edge: (Config.options?.workspaceStrip?.edge ?? "left") === "right" ? "right" : "left"

    Variants {
        model: root.enabled ? Quickshell.screens : []

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData

            anchors {
                left: root.edge === "left"
                right: root.edge === "right"
            }
            margins {
                left: root.edge === "left" ? 6 : 0
                right: root.edge === "right" ? 6 : 0
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:entropy-workspace-strip"
            WlrLayershell.layer: WlrLayer.Top

            implicitWidth: 28
            implicitHeight: Math.max(40, col.implicitHeight + 16)

            Rectangle {
                anchors.fill: parent
                radius: Appearance.rounding.full
                color: Appearance.colors.colLayer1
                border.width: 1
                border.color: Appearance.colors.colLayer0Border

                ColumnLayout {
                    id: col
                    anchors.centerIn: parent
                    spacing: 6

                    Repeater {
                        model: NiriService.workspaces.filter(ws => !ws.output || ws.output === win.modelData.name)
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool focused: modelData.is_focused ?? false
                            width: 16
                            height: focused ? 24 : 16
                            radius: Appearance.rounding.full
                            color: focused ? Appearance.colors.colPrimary : Appearance.colors.colLayer2

                            Text {
                                anchors.centerIn: parent
                                text: String(modelData.idx ?? "")
                                color: focused ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                                font.pixelSize: 10
                                font.bold: focused
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NiriService.focusWorkspace(modelData.idx)
                            }
                        }
                    }
                }
            }
        }
    }
}
