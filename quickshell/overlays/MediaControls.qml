pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    LazyLoader {
        active: GlobalStates.mediaControlsOpen

        PanelWindow {
            anchors { top: true }
            margins { top: 56 }
            color: "transparent"
            implicitWidth: 360
            implicitHeight: cardCol.implicitHeight + 32
            WlrLayershell.namespace: "quickshell:entropy-media"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                radius: Appearance.rounding.large
                color: Appearance.colors.colLayer1
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                focus: true
                Keys.onEscapePressed: GlobalStates.mediaControlsOpen = false

                ColumnLayout {
                    id: cardCol
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: MprisService.activePlayer?.identity || "Media"
                            color: Appearance.colors.colPrimary
                            font.pixelSize: 11
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "×"
                            color: Appearance.colors.colSubtext
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: GlobalStates.mediaControlsOpen = false
                            }
                        }
                    }

                    Text {
                        text: MprisService.title.length > 0 ? MprisService.title : "Nothing playing"
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: 15
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: MprisService.artist.length > 0
                        text: MprisService.artist
                        color: Appearance.colors.colSubtext
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 18

                        Repeater {
                            model: [
                                { text: "⏮", run: () => MprisService.previous() },
                                { text: MprisService.playing ? "⏸" : "▶", run: () => MprisService.togglePlaying() },
                                { text: "⏭", run: () => MprisService.next() }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                width: 38
                                height: 38
                                radius: 19
                                color: Appearance.colors.colLayer2
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.text
                                    color: Appearance.colors.colOnLayer1
                                    font.pixelSize: 15
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: modelData.run()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
