pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.core

Scope {
    id: root

    property string responseText: ""

    PolkitAgent {
        id: agent
        onAuthenticationRequestStarted: {
            root.responseText = ""
            const users = (agent.flow?.identities ?? []).filter(i => !i.isGroup)
            const username = Quickshell.env("USER") || Quickshell.env("LOGNAME")
            const preferred = users.find(i => i.string === username) ?? users[0]
            if (preferred && agent.flow.selectedIdentity !== preferred)
                agent.flow.selectedIdentity = preferred
        }
    }

    function cancel(): void {
        agent.flow?.cancelAuthenticationRequest()
        root.responseText = ""
    }

    function submit(): void {
        if (agent.flow?.isResponseRequired) {
            agent.flow.submit(root.responseText)
            root.responseText = ""
        }
    }

    LazyLoader {
        active: agent.isActive

        PanelWindow {
            id: win
            color: "transparent"

            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:entropy-polkit"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.45)

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.cancel()
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 400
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
                            text: "Authentication Required"
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 17
                            font.bold: true
                        }

                        Text {
                            text: agent.flow?.message ?? ""
                            color: Appearance.colors.colSubtext
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            visible: agent.flow?.isResponseRequired ?? false
                            Layout.fillWidth: true
                            height: 40
                            radius: Appearance.rounding.normal
                            color: Appearance.colors.colLayer2
                            border.width: 1
                            border.color: Appearance.colors.colLayer0Border

                            TextInput {
                                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: (agent.flow?.responseVisible ?? false) ? TextInput.Normal : TextInput.Password
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 14
                                focus: agent.isActive
                                text: root.responseText
                                onTextChanged: root.responseText = text
                                onAccepted: root.submit()
                                Keys.onEscapePressed: root.cancel()
                            }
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
                                    font.pixelSize: 13
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.cancel()
                                }
                            }

                            Rectangle {
                                height: 34
                                implicitWidth: okTxt.implicitWidth + 24
                                radius: Appearance.rounding.full
                                color: Appearance.colors.colPrimary
                                Text {
                                    id: okTxt
                                    anchors.centerIn: parent
                                    text: "Authenticate"
                                    color: Appearance.colors.colLayer0
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.submit()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
