pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core

Scope {
    id: root

    property var entries: []
    property string query: ""

    readonly property int limit: Config.options?.panels?.clipboardLimit ?? 60
    readonly property var filtered: {
        const q = root.query.trim().toLowerCase()
        if (q.length === 0) return root.entries.slice(0, root.limit)
        return root.entries.filter(e => e.label.toLowerCase().includes(q)).slice(0, root.limit)
    }

    Process {
        id: listProc
        property string _buf: ""
        stdout: SplitParser { onRead: line => listProc._buf += line + "\n" }
        onExited: code => {
            if (code === 0) {
                const lines = listProc._buf.split("\n").filter(Boolean)
                root.entries = lines.map(line => {
                    const tab = line.indexOf("\t")
                    const id = tab >= 0 ? line.slice(0, tab) : line
                    const label = tab >= 0 ? line.slice(tab + 1) : line
                    return { id: id, raw: line, label: label }
                })
            }
            listProc._buf = ""
        }
    }

    Connections {
        target: GlobalStates
        function onClipboardOpenChanged(): void {
            if (GlobalStates.clipboardOpen) {
                root.query = ""
                listProc.exec(["cliphist", "list"])
            }
        }
    }

    function copyEntry(entry): void {
        if (!entry) return
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "sh", entry.raw])
        GlobalStates.clipboardOpen = false
    }

    LazyLoader {
        active: GlobalStates.clipboardOpen

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-clipboard"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.4)
                Keys.onEscapePressed: GlobalStates.clipboardOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.clipboardOpen = false
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 520
                    height: 460
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 10

                        Text {
                            text: "Clipboard History"
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 38
                            radius: Appearance.rounding.full
                            color: Appearance.colors.colLayer2

                            TextInput {
                                id: clipSearch
                                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 13
                                focus: GlobalStates.clipboardOpen
                                text: root.query
                                onTextChanged: root.query = text
                                Keys.onEscapePressed: GlobalStates.clipboardOpen = false
                                onAccepted: if (root.filtered.length > 0) root.copyEntry(root.filtered[0])
                            }

                            Text {
                                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 14 }
                                visible: clipSearch.text.length === 0
                                text: "Search clipboard..."
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 13
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 4
                            model: root.filtered
                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

                            delegate: Rectangle {
                                id: row
                                required property var modelData
                                width: ListView.view.width
                                height: 36
                                radius: Appearance.rounding.small
                                color: rowMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

                                Text {
                                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                                    verticalAlignment: Text.AlignVCenter
                                    text: row.modelData.label
                                    color: Appearance.colors.colOnLayer1
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }

                                MouseArea {
                                    id: rowMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.copyEntry(row.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
