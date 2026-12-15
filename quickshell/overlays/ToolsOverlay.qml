pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    property bool recording: false
    property string noteText: ""

    Process {
        id: recProc
        onExited: root.recording = false
    }

    function toggleRecording(): void {
        if (root.recording) {
            Quickshell.execDetached(["pkill", "-INT", "wf-recorder"])
            root.recording = false
        } else {
            const rawDir = Config.options?.tools?.recordingFolder ?? "~/Videos/Recordings"
            const home = Quickshell.env("HOME") || "/tmp"
            const outDir = rawDir.startsWith("~/") ? (home + rawDir.slice(1)) : rawDir
            const ts = Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")
            const outFile = outDir + "/rec-" + ts + ".mp4"
            const audioArg = (Config.options?.tools?.recordingAudio ?? true) ? " -a" : ""
            recProc.exec(["sh", "-c", "mkdir -p \"$1\" && exec wf-recorder" + audioArg + " -f \"$2\"", "sh", outDir, outFile])
            root.recording = true
        }
    }

    LazyLoader {
        active: (Config.options?.panels?.tools ?? true) && GlobalStates.overlayOpen

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-tools"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
                Keys.onEscapePressed: GlobalStates.overlayOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.overlayOpen = false
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 460
                    implicitHeight: toolsCol.implicitHeight + 36
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        id: toolsCol
                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 18 }
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Floating Tools"
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 16
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "×"
                                color: Appearance.colors.colSubtext
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: GlobalStates.overlayOpen = false }
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 8

                            Repeater {
                                model: [
                                    { label: root.recording ? "Stop Recording" : "Record Screen", active: root.recording, run: () => root.toggleRecording() },
                                    { label: "Screenshot / OCR", active: false, run: () => { GlobalStates.overlayOpen = false; GlobalStates.regionSelectorOpen = true } },
                                    { label: "Color Picker", active: false, run: () => { GlobalStates.overlayOpen = false; Quickshell.execDetached(["hyprpicker", "-a"]) } },
                                    { label: Audio.muted ? "Unmute Audio" : "Mute Audio", active: Audio.muted, run: () => Audio.toggleMute() },
                                    { label: Notifications.silent ? "DND: ON" : "DND: OFF", active: Notifications.silent, run: () => { Notifications.silent = !Notifications.silent } },
                                    { label: "Keybinds", active: false, run: () => { GlobalStates.overlayOpen = false; GlobalStates.cheatsheetOpen = true } }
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
                            Layout.fillWidth: true
                            height: 96
                            radius: Appearance.rounding.normal
                            color: Appearance.colors.colLayer2

                            TextEdit {
                                id: noteEdit
                                anchors.fill: parent
                                anchors.margins: 10
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 12
                                wrapMode: TextEdit.Wrap
                                text: root.noteText
                                onTextChanged: root.noteText = text
                            }

                            Text {
                                anchors { top: parent.top; left: parent.left; margins: 10 }
                                visible: noteEdit.text.length === 0
                                text: "Quick scratchpad note..."
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }
    }
}
