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
        icon: "rocket_launch"
        description: root.startupPath

        Repeater {
            model: root.entries
            delegate: Rectangle {
                required property string modelData
                Layout.fillWidth: true
                height: 36
                radius: Appearance.rounding.small
                color: Appearance.colors.colLayer2

                RowLayout {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    spacing: 8
                    MaterialSymbol { text: "terminal"; iconSize: 16; color: Appearance.colors.colPrimary }
                    Text {
                        text: modelData
                        color: Appearance.colors.colOnLayer1
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }

        Text {
            visible: root.entries.length === 0
            text: "No spawn-at-startup entries found at " + root.startupPath
            color: Appearance.colors.colSubtext
            font.pixelSize: 12
        }

        SettingAction {
            icon: "edit"
            label: "Edit 50-startup.kdl in Foot"
            buttonText: "Edit"
            onActivated: Quickshell.execDetached(["foot", "nvim", root.startupPath])
        }
    }
}
