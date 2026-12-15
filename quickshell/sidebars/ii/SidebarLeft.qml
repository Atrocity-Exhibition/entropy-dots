pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.services

Scope {
    id: root

    property string query: ""
    readonly property int panelWidth: Config.options?.sidebars?.leftWidth ?? 360
    readonly property bool showWindows: Config.options?.sidebars?.showWindowsInLeft ?? true
    readonly property var filteredApps: {
        const q = root.query.trim().toLowerCase()
        const all = (DesktopEntries.applications.values ?? []).filter(a => !a.noDisplay)
        const list = q.length === 0 ? all : all.filter(a =>
            (a.name ?? "").toLowerCase().includes(q)
            || (a.genericName ?? "").toLowerCase().includes(q)
            || (a.comment ?? "").toLowerCase().includes(q)
        )
        return list.slice(0, 40)
    }

    LazyLoader {
        active: GlobalStates.sidebarLeftOpen
            && Config.matchesScreen(Config.options?.sidebars?.screens, (NiriService.currentOutput || ""))

        PanelWindow {
            id: win
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-sidebar-left"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.28)
                Keys.onEscapePressed: GlobalStates.sidebarLeftOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.sidebarLeftOpen = false
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        left: parent.left
                        margins: 12
                    }
                    width: root.panelWidth
                    radius: Appearance.rounding.large
                    color: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity)
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Launcher & Windows"
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 16
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "×"
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 18
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: GlobalStates.sidebarLeftOpen = false
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 38
                            radius: Appearance.rounding.full
                            color: Appearance.colors.colLayer2
                            border.width: 1
                            border.color: Appearance.colors.colLayer0Border

                            TextInput {
                                id: searchBox
                                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 13
                                focus: GlobalStates.sidebarLeftOpen
                                text: root.query
                                onTextChanged: root.query = text
                                Keys.onEscapePressed: GlobalStates.sidebarLeftOpen = false
                                onAccepted: {
                                    if (root.filteredApps.length > 0) {
                                        root.filteredApps[0].execute()
                                        GlobalStates.sidebarLeftOpen = false
                                    }
                                }
                            }

                            Text {
                                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 14 }
                                visible: searchBox.text.length === 0
                                text: "Search apps..."
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 13
                            }
                        }

                        ColumnLayout {
                            visible: root.showWindows && root.query.length === 0 && NiriService.windows.length > 0
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: "Open Windows (" + NiriService.windows.length + ")"
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 11
                                font.bold: true
                            }

                            Repeater {
                                model: NiriService.windows.slice(0, 6)
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    height: 30
                                    radius: Appearance.rounding.small
                                    color: modelData.is_focused ? Appearance.colors.colLayer2 : "transparent"

                                    Text {
                                        anchors { verticalCenter: parent.verticalCenter; left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8 }
                                        text: modelData.title || modelData.app_id || "Window"
                                        color: modelData.is_focused ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            NiriService.focusWindow(modelData.id)
                                            GlobalStates.sidebarLeftOpen = false
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            text: "Applications"
                            color: Appearance.colors.colSubtext
                            font.pixelSize: 11
                            font.bold: true
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 4
                            model: root.filteredApps
                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

                            delegate: Rectangle {
                                id: appRow
                                required property var modelData
                                width: ListView.view.width
                                height: 38
                                radius: Appearance.rounding.normal
                                color: appMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

                                RowLayout {
                                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                    spacing: 10

                                    IconImage {
                                        implicitSize: 22
                                        source: Quickshell.iconPath(appRow.modelData.icon, "application-x-executable")
                                    }

                                    Text {
                                        text: appRow.modelData.name
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 13
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                MouseArea {
                                    id: appMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        appRow.modelData.execute()
                                        GlobalStates.sidebarLeftOpen = false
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
