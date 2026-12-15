pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.services

Scope {
    id: root

    readonly property bool enabled: Config.options?.dock?.enable ?? true
    readonly property string style: Config.options?.dock?.style ?? "notch"
    readonly property bool hoverToReveal: Config.options?.dock?.hoverToReveal ?? true
    readonly property var screenFilter: Config.options?.dock?.screens ?? []
    readonly property var pinnedIds: Config.options?.dock?.pinned ?? ["org.gnome.Nautilus", "foot", "zen-browser"]

    readonly property var dockItems: {
        const runningByApp = {}
        for (const w of NiriService.windows ?? []) {
            const appId = String(w.app_id ?? "").toLowerCase()
            if (!appId) continue
            if (!runningByApp[appId]) runningByApp[appId] = []
            runningByApp[appId].push(w)
        }

        const seen = {}
        const items = []
        const addItem = (rawId, pinned) => {
            const key = rawId.toLowerCase()
            if (seen[key]) return
            seen[key] = true
            const entry = DesktopEntries.byId(rawId) ?? DesktopEntries.heuristicLookup(rawId)
            const wins = runningByApp[key] ?? []
            items.push({
                id: rawId,
                name: entry?.name ?? rawId,
                icon: entry?.icon ? Quickshell.iconPath(entry.icon, "application-x-executable") : Quickshell.iconPath("application-x-executable"),
                entry: entry,
                windows: wins,
                focused: wins.some(w => w.is_focused),
                pinned: pinned
            })
        }

        for (const pid of root.pinnedIds) addItem(String(pid), true)
        for (const w of NiriService.windows ?? []) {
            if (w.app_id) addItem(String(w.app_id), false)
        }
        return items
    }

    Variants {
        model: root.enabled
            ? Quickshell.screens.filter(s => root.screenFilter.length === 0 || root.screenFilter.includes(s.name))
            : []

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            property bool hovered: false
            readonly property bool shown: !root.hoverToReveal || hovered

            anchors { bottom: true }
            margins { bottom: root.style === "island" ? 10 : 0 }
            color: "transparent"
            exclusiveZone: root.hoverToReveal ? 0 : 62
            WlrLayershell.namespace: "quickshell:entropy-dock"
            WlrLayershell.layer: WlrLayer.Top

            implicitWidth: Math.max(120, row.implicitWidth + 24)
            implicitHeight: win.shown ? 58 : 6

            Behavior on implicitHeight {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            HoverHandler {
                onHoveredChanged: win.hovered = hovered
            }

            Rectangle {
                anchors.fill: parent
                visible: win.shown
                color: Appearance.colors.colLayer1
                topLeftRadius: Appearance.rounding.large
                topRightRadius: Appearance.rounding.large
                bottomLeftRadius: root.style === "island" ? Appearance.rounding.large : 0
                bottomRightRadius: root.style === "island" ? Appearance.rounding.large : 0
                border.width: 1
                border.color: Appearance.colors.colLayer0Border

                RowLayout {
                    id: row
                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        model: root.dockItems
                        delegate: Rectangle {
                            id: btn
                            required property var modelData
                            width: 42
                            height: 42
                            radius: Appearance.rounding.normal
                            color: btnMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 28
                                source: btn.modelData.icon
                            }

                            // Running / focused indicator dot
                            Rectangle {
                                visible: (btn.modelData.windows?.length ?? 0) > 0
                                anchors {
                                    bottom: parent.bottom
                                    horizontalCenter: parent.horizontalCenter
                                    bottomMargin: 2
                                }
                                width: btn.modelData.focused ? 12 : 5
                                height: 3
                                radius: 2
                                color: btn.modelData.focused ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                            }

                            MouseArea {
                                id: btnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const wins = btn.modelData.windows ?? []
                                    if (wins.length > 0) NiriService.focusWindow(wins[0].id)
                                    else if (btn.modelData.entry) btn.modelData.entry.execute()
                                    else Quickshell.execDetached([btn.modelData.id])
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
