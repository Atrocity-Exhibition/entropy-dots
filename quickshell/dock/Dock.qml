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
    readonly property string position: (Config.options?.dock?.position ?? "bottom") === "top" ? "top" : "bottom"
    readonly property bool hoverToReveal: Config.options?.dock?.hoverToReveal ?? true
    readonly property int dockHeight: Config.options?.dock?.height ?? 58
    readonly property int iconSize: Config.options?.dock?.iconSize ?? 28
    readonly property bool showWindowDots: Config.options?.dock?.showWindowDots ?? true
    readonly property bool separatePinned: Config.options?.dock?.separatePinnedFromRunning ?? true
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
        const pinnedItems = []
        const runningItems = []
        const makeItem = (rawId, pinned) => {
            const key = rawId.toLowerCase()
            if (seen[key]) return null
            seen[key] = true
            const entry = DesktopEntries.byId(rawId) ?? DesktopEntries.heuristicLookup(rawId)
            const wins = runningByApp[key] ?? []
            return {
                id: rawId,
                name: entry?.name ?? rawId,
                icon: entry?.icon ? Quickshell.iconPath(entry.icon, "application-x-executable") : Quickshell.iconPath("application-x-executable"),
                entry: entry,
                windows: wins,
                focused: wins.some(w => w.is_focused),
                pinned: pinned,
                separator: false
            }
        }

        for (const pid of root.pinnedIds) {
            const it = makeItem(String(pid), true)
            if (it) pinnedItems.push(it)
        }
        for (const w of NiriService.windows ?? []) {
            if (w.app_id) {
                const it = makeItem(String(w.app_id), false)
                if (it) runningItems.push(it)
            }
        }
        if (root.separatePinned && pinnedItems.length > 0 && runningItems.length > 0)
            return pinnedItems.concat([{ separator: true }]).concat(runningItems)
        return pinnedItems.concat(runningItems)
    }

    Variants {
        model: root.enabled
            ? Quickshell.screens.filter(s => Config.matchesScreen(Config.options?.dock?.screens, s.name))
            : []

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            property bool hovered: false
            readonly property bool shown: !root.hoverToReveal || hovered

            anchors {
                bottom: root.position === "bottom"
                top: root.position === "top"
            }
            margins {
                bottom: root.position === "bottom" && root.style === "island" ? 10 : 0
                top: root.position === "top" && root.style === "island" ? 10 : 0
            }
            color: "transparent"
            exclusiveZone: root.hoverToReveal ? 0 : (root.dockHeight + 4)
            WlrLayershell.namespace: "quickshell:entropy-dock"
            WlrLayershell.layer: WlrLayer.Top

            implicitWidth: Math.max(120, row.implicitWidth + 24)
            implicitHeight: win.shown ? root.dockHeight : 6

            Behavior on implicitHeight {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: Appearance.animDuration(160); easing.type: Easing.OutCubic }
            }

            HoverHandler { onHoveredChanged: win.hovered = hovered }

            Rectangle {
                anchors.fill: parent
                visible: win.shown
                color: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, Appearance.surfaceOpacity)
                topLeftRadius: (root.style === "island" || root.position === "bottom") ? Appearance.rounding.large : 0
                topRightRadius: (root.style === "island" || root.position === "bottom") ? Appearance.rounding.large : 0
                bottomLeftRadius: (root.style === "island" || root.position === "top") ? Appearance.rounding.large : 0
                bottomRightRadius: (root.style === "island" || root.position === "top") ? Appearance.rounding.large : 0
                border.width: 1
                border.color: Appearance.colors.colLayer0Border

                RowLayout {
                    id: row
                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        model: root.dockItems
                        delegate: Item {
                            id: slot
                            required property var modelData
                            readonly property bool isSep: modelData.separator === true
                            implicitWidth: isSep ? 8 : (root.iconSize + 14)
                            implicitHeight: root.iconSize + 14

                            Rectangle {
                                visible: slot.isSep
                                anchors.centerIn: parent
                                width: 1
                                height: root.iconSize * 0.8
                                color: Appearance.colors.colLayer0Border
                            }

                            Rectangle {
                                visible: !slot.isSep
                                anchors.fill: parent
                                radius: Appearance.rounding.normal
                                color: btnMouse.containsMouse ? Appearance.colors.colLayer2 : "transparent"

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: root.iconSize
                                    source: slot.modelData.icon ?? ""
                                }

                                Rectangle {
                                    visible: root.showWindowDots && (slot.modelData.windows?.length ?? 0) > 0
                                    anchors {
                                        bottom: parent.bottom
                                        horizontalCenter: parent.horizontalCenter
                                        bottomMargin: 2
                                    }
                                    width: slot.modelData.focused ? 12 : 5
                                    height: 3
                                    radius: 2
                                    color: slot.modelData.focused ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                                }

                                MouseArea {
                                    id: btnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const wins = slot.modelData.windows ?? []
                                        if (wins.length > 0) NiriService.focusWindow(wins[0].id)
                                        else if (slot.modelData.entry) slot.modelData.entry.execute()
                                        else Quickshell.execDetached([slot.modelData.id])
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
