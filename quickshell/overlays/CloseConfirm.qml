pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    property var targetWindow: null

    function requestClose(): void {
        const win = NiriService.activeWindow
        if (!win) {
            NiriService.action(["close-window"])
            return
        }
        if (!(Config.options?.system?.closeConfirm?.enable ?? false)) {
            NiriService.action(["close-window", "--id", String(win.id)])
            return
        }
        root.targetWindow = win
        GlobalStates.closeConfirmOpen = true
    }

    function confirm(): void {
        const id = root.targetWindow?.id
        GlobalStates.closeConfirmOpen = false
        root.targetWindow = null
        if (id !== undefined)
            NiriService.action(["close-window", "--id", String(id)])
        else
            NiriService.action(["close-window"])
    }

    function cancel(): void {
        GlobalStates.closeConfirmOpen = false
        root.targetWindow = null
    }

    LazyLoader {
        active: GlobalStates.closeConfirmOpen

        PanelWindow {
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:entropy-close-confirm"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.45)
                focus: true
                Keys.onEscapePressed: root.cancel()
                Keys.onReturnPressed: root.confirm()

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.cancel()
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 360
                    implicitHeight: box.implicitHeight + 40
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        id: box
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 20
                        }
                        spacing: 12

                        Text {
                            text: "Close window?"
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 17
                            font.bold: true
                        }

                        Text {
                            text: root.targetWindow?.title || root.targetWindow?.app_id || "Focused window"
                            color: Appearance.colors.colSubtext
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Item { Layout.fillWidth: true }

                            Rectangle {
                                height: 34
                                implicitWidth: cancelTxt.implicitWidth + 24
                                radius: Appearance.rounding.full
                                color: Appearance.colors.colLayer2
                                Text {
                                    id: cancelTxt
                                    anchors.centerIn: parent
                                    text: "Cancel"
                                    color: Appearance.colors.colOnLayer1
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.cancel()
                                }
                            }

                            Rectangle {
                                height: 34
                                implicitWidth: closeTxt.implicitWidth + 24
                                radius: Appearance.rounding.full
                                color: Appearance.colors.colSecondary
                                Text {
                                    id: closeTxt
                                    anchors.centerIn: parent
                                    text: "Close"
                                    color: Appearance.colors.colLayer0
                                    font.bold: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.confirm()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
