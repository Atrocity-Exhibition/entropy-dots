pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    readonly property int panelWidth: Config.options?.sidebars?.rightWidth ?? 360
    readonly property var widgets: Config.options?.sidebars?.widgets ?? ["week", "media", "controls", "note"]

    LazyLoader {
        active: GlobalStates.sidebarRightOpen
            && Config.matchesScreen(Config.options?.sidebars?.screens, (NiriService.currentOutput || ""))

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-sidebar-right"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.28)
                focus: true
                Keys.onEscapePressed: GlobalStates.sidebarRightOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.sidebarRightOpen = false
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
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
                        spacing: 14

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Quick Panel"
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
                                    onClicked: GlobalStates.sidebarRightOpen = false
                                }
                            }
                        }

                        GridLayout {
                            visible: root.widgets.includes("controls")
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 8

                            Repeater {
                                model: [
                                    { label: Appearance.darkMode ? "Dark Mode" : "Light Mode", active: Appearance.darkMode, run: () => ThemeService.setDarkMode(!Appearance.darkMode) },
                                    { label: "Match Wall", active: Appearance.matchWallpaper, run: () => ThemeService.setMatchWallpaper(!Appearance.matchWallpaper) },
                                    { label: Notifications.silent ? "DND On" : "DND Off", active: Notifications.silent, run: () => { Notifications.silent = !Notifications.silent } },
                                    { label: Audio.muted ? "Unmute" : "Mute", active: Audio.muted, run: () => Audio.toggleMute() },
                                    { label: "Orbit", active: GlobalStates.overviewOpen, run: () => { GlobalStates.sidebarRightOpen = false; GlobalStates.toggleOrbit() } },
                                    { label: "Session", active: false, run: () => { GlobalStates.sidebarRightOpen = false; GlobalStates.sessionOpen = true } }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    height: 38
                                    radius: Appearance.rounding.normal
                                    color: modelData.active ? Appearance.colors.colPrimary : Appearance.colors.colLayer2

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        color: modelData.active ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                                        font.pixelSize: 12
                                        font.bold: modelData.active
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: modelData.run()
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: root.widgets.includes("media") && MprisService.title.length > 0
                            Layout.fillWidth: true
                            implicitHeight: mediaCol.implicitHeight + 20
                            radius: Appearance.rounding.normal
                            color: Appearance.colors.colLayer2

                            ColumnLayout {
                                id: mediaCol
                                anchors { fill: parent; margins: 10 }
                                spacing: 6

                                Text {
                                    text: MprisService.title
                                    color: Appearance.colors.colOnLayer1
                                    font.pixelSize: 13
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    visible: MprisService.artist.length > 0
                                    text: MprisService.artist
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                RowLayout {
                                    spacing: 12
                                    Text {
                                        text: "⏮"
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisService.previous() }
                                    }
                                    Text {
                                        text: MprisService.playing ? "⏸" : "▶"
                                        color: Appearance.colors.colPrimary
                                        font.pixelSize: 16
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisService.togglePlaying() }
                                    }
                                    Text {
                                        text: "⏭"
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisService.next() }
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Notifications (" + Notifications.list.length + ")"
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 12
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Text {
                                visible: Notifications.list.length > 0
                                text: "Clear"
                                color: Appearance.colors.colPrimary
                                font.pixelSize: 12
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Notifications.dismissAll()
                                }
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 6
                            model: Notifications.list
                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

                            delegate: Rectangle {
                                id: nRow
                                required property var modelData
                                width: ListView.view.width
                                implicitHeight: nCol.implicitHeight + 16
                                radius: Appearance.rounding.normal
                                color: Appearance.colors.colLayer2

                                ColumnLayout {
                                    id: nCol
                                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 8 }
                                    spacing: 2

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: nRow.modelData.appName || "Notification"
                                            color: Appearance.colors.colPrimary
                                            font.pixelSize: 10
                                            font.bold: true
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: "×"
                                            color: Appearance.colors.colSubtext
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Notifications.dismiss(nRow.modelData.id)
                                            }
                                        }
                                    }
                                    Text {
                                        text: nRow.modelData.summary ?? ""
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 12
                                        font.bold: true
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        visible: (nRow.modelData.body ?? "").length > 0
                                        text: nRow.modelData.body ?? ""
                                        color: Appearance.colors.colSubtext
                                        font.pixelSize: 11
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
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
