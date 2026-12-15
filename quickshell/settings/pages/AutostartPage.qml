pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.settings.ui

ColumnLayout {
    id: root
    spacing: 24

    readonly property string startupPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/niri/config.d/50-startup.kdl"
    property var entries: []

    FileView {
        id: startupFile
        path: root.startupPath
        printErrors: false
        onLoaded: {
            const out = []
            for (const raw of startupFile.text().split("\n")) {
                const line = raw.trim()
                if (line.startsWith("spawn-at-startup")) out.push(line.replace("spawn-at-startup", "").trim())
            }
            root.entries = out
        }
    }

    SectionCard {
        title: "Niri Startup Commands"
        description: root.startupPath

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Repeater {
                model: root.entries
                delegate: Item {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: row.implicitHeight
                    SettingRow {
                        id: row
                        width: parent.width
                        tileTop: parent.index === 0
                        tileBottom: parent.index === root.entries.length - 1
                        icon: "terminal"
                        label: parent.modelData
                    }
                }
            }
        }

        SettingRow {
            visible: root.entries.length === 0
            icon: "info"
            label: "No spawn-at-startup entries found"
            description: root.startupPath
        }

        SettingAction {
            icon: "edit"
            label: "Edit 50-startup.kdl in Foot"
            buttonText: "Edit"
            onActivated: Quickshell.execDetached(["foot", "nvim", root.startupPath])
        }
    }
}
