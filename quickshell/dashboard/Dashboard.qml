pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    readonly property bool enabled: Config.options?.dashboard?.enable ?? true
    readonly property real widthRatio: Config.options?.dashboard?.widthRatio ?? 0.62
    readonly property bool showHeader: Config.options?.dashboard?.showHeader ?? true
    readonly property bool showPowerButtons: Config.options?.dashboard?.showPowerButtons ?? true

    LazyLoader {
        active: root.enabled && GlobalStates.dashboardOpen

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-dashboard"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Appearance.scrimOpacity)
                focus: true
                Keys.onEscapePressed: GlobalStates.dashboardOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.dashboardOpen = false
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 80, Math.round(parent.width * root.widthRatio))
                    implicitHeight: dashCol.implicitHeight + 40
                    radius: Appearance.rounding.large
                    color: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity)
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        id: dashCol
                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
                        spacing: 16

                        RowLayout {
                            visible: root.showHeader
                            Layout.fillWidth: true
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: Qt.formatTime(new Date(), "hh:mm")
                                    color: Appearance.colors.colOnLayer0
                                    font.pixelSize: 32
                                    font.bold: true
                                }
                                Text {
                                    text: Qt.formatDate(new Date(), "dddd, MMM d")
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 13
                                }
                            }
                            Text {
                                text: (Appearance.activeTheme?.name ?? Appearance.presetId)
                                color: Appearance.colors.colPrimary
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            columnSpacing: 12
                            rowSpacing: 12

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 110
                                radius: Appearance.rounding.normal
                                color: Appearance.colors.colLayer2

                                ColumnLayout {
                                    anchors { fill: parent; margins: 12 }
                                    spacing: 6
                                    Text { text: "System"; color: Appearance.colors.colPrimary; font.bold: true; font.pixelSize: 12 }
                                    Text {
                                        text: Audio.muted ? "Audio: Muted" : ("Volume: " + Math.round(Audio.volume * 100) + "%")
                                        color: Appearance.colors.colOnLayer1; font.pixelSize: 12
                                    }
                                    Text {
                                        visible: Battery.available
                                        text: "Battery: " + Battery.percent + "%" + (Battery.charging ? " (Charging)" : "")
                                        color: Appearance.colors.colOnLayer1; font.pixelSize: 12
                                    }
                                    Text {
                                        text: "Windows: " + NiriService.windows.length
                                        color: Appearance.colors.colSubtext; font.pixelSize: 12
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 110
                                radius: Appearance.rounding.normal
                                color: Appearance.colors.colLayer2

                                ColumnLayout {
                                    anchors { fill: parent; margins: 12 }
                                    spacing: 6
                                    Text { text: "Media"; color: Appearance.colors.colPrimary; font.bold: true; font.pixelSize: 12 }
                                    Text {
                                        text: MprisService.title.length > 0 ? MprisService.title : "Nothing playing"
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        visible: MprisService.title.length > 0
                                        text: MprisService.playing ? "⏸ Pause" : "▶ Play"
                                        color: Appearance.colors.colPrimary
                                        font.pixelSize: 12
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisService.togglePlaying() }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 110
                                radius: Appearance.rounding.normal
                                color: Appearance.colors.colLayer2

                                ColumnLayout {
                                    anchors { fill: parent; margins: 12 }
                                    spacing: 6
                                    Text { text: "Notifications"; color: Appearance.colors.colPrimary; font.bold: true; font.pixelSize: 12 }
                                    Text {
                                        text: Notifications.list.length + " stored" + (Notifications.silent ? " (DND)" : "")
                                        color: Appearance.colors.colOnLayer1; font.pixelSize: 12
                                    }
                                    Text {
                                        text: "Open Orbit"
                                        color: Appearance.colors.colPrimary; font.pixelSize: 12
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                GlobalStates.dashboardOpen = false
                                                GlobalStates.toggleOrbit()
                                            }
                                        }
                                    }
                                    Text {
                                        visible: root.showPowerButtons
                                        text: "Session Menu"
                                        color: Appearance.colors.colSubtext; font.pixelSize: 12
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                GlobalStates.dashboardOpen = false
                                                GlobalStates.sessionOpen = true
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
    }
}
