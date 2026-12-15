pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.services

Scope {
    id: root

    property string appQuery: ""
    readonly property var matchedApps: {
        const q = root.appQuery.trim().toLowerCase()
        const all = (DesktopEntries.applications.values ?? []).filter(a => !a.noDisplay)
        return (q.length === 0 ? all : all.filter(a =>
            (a.name ?? "").toLowerCase().includes(q)
            || (a.genericName ?? "").toLowerCase().includes(q)
        )).slice(0, 12)
    }

    readonly property bool orbitEnabled: Config.options?.orbit?.enable ?? true
    readonly property bool hotCornerEnabled: orbitEnabled && (Config.options?.orbit?.hotCornerEnable ?? true)
    readonly property string hotCorner: Config.options?.orbit?.hotCorner ?? "bottomRight"
    readonly property int hotCornerDwellMs: Config.options?.orbit?.hotCornerDwellMs ?? 0
    readonly property real orbitScrimOpacity: (Config.options?.orbit?.scrimDim ?? 35) / 100.0

    LazyLoader {
        active: root.hotCornerEnabled && !GlobalStates.overviewOpen && !GlobalStates.lockOpen

        PanelWindow {
            anchors {
                top: root.hotCorner.startsWith("top")
                bottom: root.hotCorner.startsWith("bottom")
                left: root.hotCorner.endsWith("Left")
                right: root.hotCorner.endsWith("Right")
            }
            implicitWidth: 6
            implicitHeight: 6
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:entropy-orbit-corner"
            WlrLayershell.layer: WlrLayer.Overlay

            Timer {
                id: dwellTimer
                interval: Math.max(0, root.hotCornerDwellMs)
                onTriggered: {
                    GlobalStates.overviewMode = "orbit"
                    GlobalStates.overviewOpen = true
                }
            }

            HoverHandler {
                onHoveredChanged: {
                    if (hovered) {
                        if (root.hotCornerDwellMs <= 0) {
                            GlobalStates.overviewMode = "orbit"
                            GlobalStates.overviewOpen = true
                        } else {
                            dwellTimer.restart()
                        }
                    } else {
                        dwellTimer.stop()
                    }
                }
            }
        }
    }

    LazyLoader {
        active: GlobalStates.overviewOpen

        PanelWindow {
            id: win
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-overview"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, GlobalStates.overviewMode === "orbit" ? root.orbitScrimOpacity : Appearance.scrimOpacity)
                Keys.onEscapePressed: GlobalStates.overviewOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.overviewOpen = false
                }

                OrbitView {
                    visible: GlobalStates.overviewMode === "orbit"
                    anchors.fill: parent
                    screenName: win.screen?.name ?? ""
                }

                Rectangle {
                    visible: GlobalStates.overviewMode !== "orbit"
                    anchors.centerIn: parent
                    width: 540
                    implicitHeight: ovCol.implicitHeight + 36
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        id: ovCol
                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 18 }
                        spacing: 12

                        Rectangle {
                            Layout.fillWidth: true
                            height: 42
                            radius: Appearance.rounding.full
                            color: Appearance.colors.colLayer2

                            TextInput {
                                id: appSearch
                                anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 14
                                focus: GlobalStates.overviewOpen && GlobalStates.overviewMode !== "orbit"
                                text: root.appQuery
                                onTextChanged: root.appQuery = text
                                Keys.onEscapePressed: GlobalStates.overviewOpen = false
                                onAccepted: {
                                    if (root.matchedApps.length > 0) {
                                        root.matchedApps[0].execute()
                                        GlobalStates.overviewOpen = false
                                    }
                                }
                            }

                            Text {
                                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 16 }
                                visible: appSearch.text.length === 0
                                text: "Search applications..."
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 13
                            }
                        }

                        Repeater {
                            model: root.matchedApps
                            delegate: Rectangle {
                                id: ovApp
                                required property var modelData
                                Layout.fillWidth: true
                                height: 38
                                radius: Appearance.rounding.normal
                                color: ovMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

                                RowLayout {
                                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                                    spacing: 10
                                    IconImage {
                                        implicitSize: 22
                                        source: Quickshell.iconPath(ovApp.modelData.icon, "application-x-executable")
                                    }
                                    Text {
                                        text: ovApp.modelData.name
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 13
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    id: ovMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        ovApp.modelData.execute()
                                        GlobalStates.overviewOpen = false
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
