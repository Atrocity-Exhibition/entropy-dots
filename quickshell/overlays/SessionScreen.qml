pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core

Scope {
    id: root

    readonly property var actions: [
        { label: "Lock", run: () => { GlobalStates.sessionOpen = false; GlobalStates.lockOpen = true } },
        {
            label: "Suspend",
            run: () => {
                GlobalStates.sessionOpen = false
                if (Config.options?.system?.security?.lockBeforeSleep ?? true)
                    GlobalStates.lockOpen = true
                Quickshell.execDetached(["systemctl", "suspend"])
            }
        },
        { label: "Logout", run: () => { GlobalStates.sessionOpen = false; Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"]) } },
        { label: "Reboot", run: () => { GlobalStates.sessionOpen = false; Quickshell.execDetached(["systemctl", "reboot"]) } },
        { label: "Poweroff", run: () => { GlobalStates.sessionOpen = false; Quickshell.execDetached(["systemctl", "poweroff"]) } }
    ]

    LazyLoader {
        active: GlobalStates.sessionOpen

        PanelWindow {
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:entropy-session"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Appearance.scrimOpacity + 0.15)
                focus: true
                Keys.onEscapePressed: GlobalStates.sessionOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.sessionOpen = false
                }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 14

                    Repeater {
                        model: root.actions
                        delegate: Rectangle {
                            required property var modelData
                            width: 112
                            height: 84
                            radius: Appearance.rounding.large
                            color: mouse.containsMouse ? Appearance.colors.colLayer2 : Appearance.colors.colLayer1
                            border.width: 1
                            border.color: mouse.containsMouse ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 15
                                font.bold: true
                            }

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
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
