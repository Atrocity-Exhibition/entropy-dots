pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.core
import qs.settings.ui

ColumnLayout {
    id: root
    spacing: 14

    readonly property string bindsPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/niri/config.d/70-binds.kdl"
    property var bindings: []
    property string filterText: ""

    readonly property var filtered: {
        const q = root.filterText.trim().toLowerCase()
        if (q.length === 0) return root.bindings.slice(0, 60)
        return root.bindings.filter(b => b.key.toLowerCase().includes(q) || b.action.toLowerCase().includes(q)).slice(0, 60)
    }

    FileView {
        id: bindsFile
        path: root.bindsPath
        printErrors: false
        onLoaded: {
            const out = []
            for (const raw of bindsFile.text().split("\n")) {
                const line = raw.trim()
                if (!line || line.startsWith("//") || line === "binds {" || line === "}") continue
                const m = line.match(/^([A-Za-z0-9_+]+)\s+.*?\{\s*(.+?)\s*;?\s*\}$/)
                if (m) out.push({ key: m[1], action: m[2] })
            }
            root.bindings = out
        }
    }

    SectionCard {
        title: "Keybindings (" + root.bindings.length + ")"
        icon: "edit"

        SettingAction {
            icon: "terminal"
            label: "Edit 70-binds.kdl in Foot"
            description: root.bindsPath
            buttonText: "Open"
            accent: true
            onActivated: Quickshell.execDetached(["foot", "nvim", root.bindsPath])
        }

        SettingText {
            icon: "search"
            label: "Filter binds"
            placeholder: "Mod+Space, orbit, audio, workspace..."
            textValue: root.filterText
            onCommitted: v => root.filterText = v
        }

        Repeater {
            model: root.filtered
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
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
                        Layout.preferredWidth: 180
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
