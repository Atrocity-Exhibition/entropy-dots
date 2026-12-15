pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.core
import qs.settings.ui

ColumnLayout {
    id: root
    spacing: 24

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
        title: "Cheatsheet Overlay"

        SettingSwitch { icon: "apps"; label: "Show category icons"; configKey: "shortcuts.showIcons"; defaultValue: true }
        SettingSwitch { icon: "density_small"; label: "Compact rows"; configKey: "shortcuts.compact"; defaultValue: false }
        SettingAction {
            icon: "keyboard"
            label: "Open Cheatsheet Overlay"
            description: "Requires entropy shell running (or Mod+/)"
            buttonText: "Toggle"
            onActivated: Quickshell.execDetached(["entropy", "ipc", "cheatsheet", "toggle"])
        }
    }

    SectionCard {
        title: "Keybindings (" + root.bindings.length + ")"

        SettingAction {
            icon: "edit"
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

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Repeater {
                model: root.filtered
                delegate: Item {
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: row.implicitHeight
                    SettingRow {
                        id: row
                        width: parent.width
                        tileTop: parent.index === 0
                        tileBottom: parent.index === root.filtered.length - 1
                        label: parent.modelData.key
                        valueText: parent.modelData.action
                    }
                }
            }
        }
    }
}
