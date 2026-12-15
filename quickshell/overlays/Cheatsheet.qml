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

    readonly property string bindsPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/niri/config.d/70-binds.kdl"
    property var bindings: []
    property string query: ""

    readonly property var filtered: {
        const q = root.query.trim().toLowerCase()
        if (q.length === 0) return root.bindings
        return root.bindings.filter(b => b.key.toLowerCase().includes(q) || b.action.toLowerCase().includes(q))
    }

    FileView {
        id: bindsFile
        path: root.bindsPath
        printErrors: false
        onLoaded: root._parse(bindsFile.text())
    }

    Connections {
        target: GlobalStates
        function onCheatsheetOpenChanged(): void {
            if (GlobalStates.cheatsheetOpen) {
                root.query = ""
                bindsFile.reload()
            }
        }
    }

    function _parse(text: string): void {
        const out = []
        for (const raw of text.split("\n")) {
            const line = raw.trim()
            if (!line || line.startsWith("//") || line === "binds {" || line === "}") continue
            const m = line.match(/^([A-Za-z0-9_+]+)\s+.*?\{\s*(.+?)\s*;?\s*\}$/)
            if (m) out.push({ key: m[1], action: m[2] })
        }
        root.bindings = out
    }

    LazyLoader {
        active: GlobalStates.cheatsheetOpen

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-cheatsheet"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.48)
                Keys.onEscapePressed: GlobalStates.cheatsheetOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.cheatsheetOpen = false
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 80, 820)
                    height: Math.min(parent.height - 80, 560)
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    MouseArea { anchors.fill: parent }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Keybindings (" + root.filtered.length + ")"
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 18
                                font.bold: true
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                width: 240
                                height: 34
                                radius: Appearance.rounding.full
                                color: Appearance.colors.colLayer2

                                TextInput {
                                    id: csSearch
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Appearance.colors.colOnLayer1
                                    font.pixelSize: 12
                                    focus: GlobalStates.cheatsheetOpen
                                    text: root.query
                                    onTextChanged: root.query = text
                                    Keys.onEscapePressed: GlobalStates.cheatsheetOpen = false
                                }
                                Text {
                                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 12 }
                                    visible: csSearch.text.length === 0
                                    text: "Filter binds..."
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 12
                                }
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
                                required property var modelData
                                width: ListView.view.width
                                height: 32
                                radius: Appearance.rounding.small
                                color: Appearance.colors.colLayer2

                                RowLayout {
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    spacing: 12
                                    Text {
                                        text: modelData.key
                                        color: Appearance.colors.colPrimary
                                        font.pixelSize: 12
                                        font.bold: true
                                        Layout.preferredWidth: 190
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: modelData.action
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 12
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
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
