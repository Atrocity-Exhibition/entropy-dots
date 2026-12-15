pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.core

Scope {
    id: root

    property string password: ""
    property bool busy: false
    property bool failed: false

    function submit(): void {
        if (!GlobalStates.lockOpen || root.busy || root.password.length === 0) return
        root.busy = true
        root.failed = false
        if (!pam.start()) {
            root.busy = false
            root.failed = true
        }
    }

    Connections {
        target: GlobalStates
        function onLockOpenChanged(): void {
            if (!GlobalStates.lockOpen) {
                if (pam.active) pam.abort()
                root.password = ""
                root.busy = false
                root.failed = false
            }
        }
    }

    PamContext {
        id: pam
        onPamMessage: {
            if (this.responseRequired) this.respond(root.password)
        }
        onCompleted: result => {
            root.busy = false
            if (result === PamResult.Success) {
                root.password = ""
                GlobalStates.lockOpen = false
            } else {
                root.password = ""
                root.failed = true
            }
        }
    }

    WlSessionLock {
        locked: GlobalStates.lockOpen

        WlSessionLockSurface {
            color: Appearance.colors.colLayer0

            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colLayer0

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 16
                    width: 320

                    Text {
                        id: clockText
                        Layout.alignment: Qt.AlignHCenter
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: 56
                        font.bold: true
                        text: Qt.formatTime(new Date(), "hh:mm")

                        Timer {
                            interval: 1000
                            running: GlobalStates.lockOpen
                            repeat: true
                            onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm")
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        color: Appearance.colors.colSubtext
                        font.pixelSize: 14
                        text: Quickshell.env("USER") || "Locked"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 44
                        radius: Appearance.rounding.full
                        color: Appearance.colors.colLayer1
                        border.width: 1
                        border.color: root.failed
                            ? Appearance.colors.colSecondary
                            : Appearance.colors.colLayer0Border

                        TextInput {
                            id: input
                            anchors {
                                fill: parent
                                leftMargin: 18
                                rightMargin: 18
                            }
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 15
                            focus: GlobalStates.lockOpen
                            text: root.password
                            onTextChanged: {
                                root.password = text
                                if (text.length > 0) root.failed = false
                            }
                            onAccepted: root.submit()
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: input.text.length === 0
                            text: root.busy ? "Unlocking..." : "Password"
                            color: Appearance.colors.colSubtext
                            font.pixelSize: 14
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        visible: root.failed
                        text: "Authentication failed"
                        color: Appearance.colors.colSecondary
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
