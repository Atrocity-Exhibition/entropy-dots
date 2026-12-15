pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.core
import qs.services

Item {
    id: root

    required property string screenName
    property string filterText: ""

    readonly property string stageMode: Config.options?.orbit?.stageMode ?? "orbital"
    readonly property int maxVisible: Config.options?.orbit?.visibleWorkspaces ?? 5
    readonly property real coreScale: (Config.options?.orbit?.coreSizePercent ?? 48) / 48.0
    readonly property real satScale: (Config.options?.orbit?.satelliteSizePercent ?? 42) / 42.0
    readonly property bool showLabels: Config.options?.orbit?.showWorkspaceLabels ?? true
    readonly property bool showWallpaper: Config.options?.orbit?.showWorkspaceWallpaper ?? true
    readonly property bool closeOnSelect: Config.options?.orbit?.closeOnSelect ?? true

    readonly property var screenWorkspaces: {
        const list = NiriService.workspaces.filter(
            ws => !root.screenName || !ws.output || ws.output === root.screenName
        )
        return list.slice(0, Math.max(1, root.maxVisible))
    }
    readonly property var focusedWs: screenWorkspaces.find(w => w.is_focused) ?? screenWorkspaces[0] ?? null
    readonly property int focusedIdx: Math.max(0, screenWorkspaces.findIndex(w => w.id === focusedWs?.id))

    function windowsForWorkspace(wsId): var {
        const q = root.filterText.trim().toLowerCase()
        return (NiriService.windows ?? []).filter(w => {
            if (w.workspace_id !== wsId) return false
            if (q.length === 0) return true
            return String(w.title ?? "").toLowerCase().includes(q)
                || String(w.app_id ?? "").toLowerCase().includes(q)
        })
    }

    function stepWorkspace(delta: int): void {
        if (screenWorkspaces.length === 0) return
        const next = Math.max(0, Math.min(screenWorkspaces.length - 1, focusedIdx + delta))
        const target = screenWorkspaces[next]
        NiriService.focusWorkspace(target.idx, target.output ?? "")
    }

    function iconForWindow(w): string {
        const appId = String(w?.app_id ?? "")
        if (!appId) return Quickshell.iconPath("application-x-executable")
        const entry = DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId)
        return entry?.icon ? Quickshell.iconPath(entry.icon, "application-x-executable") : Quickshell.iconPath("application-x-executable")
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 36
        spacing: 20

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 12

            Rectangle {
                width: 400
                height: 42
                radius: Appearance.rounding.full
                color: Appearance.colors.colLayer1
                border.width: 1
                border.color: lensInput.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border

                TextInput {
                    id: lensInput
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Appearance.colors.colOnLayer1
                    font.pixelSize: 14
                    focus: GlobalStates.overviewOpen && GlobalStates.overviewMode === "orbit"
                    text: root.filterText
                    onTextChanged: root.filterText = text
                    Keys.onEscapePressed: GlobalStates.overviewOpen = false
                    Keys.onLeftPressed: if (lensInput.text.length === 0) root.stepWorkspace(-1)
                    Keys.onRightPressed: if (lensInput.text.length === 0) root.stepWorkspace(1)
                    onAccepted: {
                        const q = root.filterText.trim().toLowerCase()
                        const match = (NiriService.windows ?? []).find(w =>
                            String(w.title ?? "").toLowerCase().includes(q)
                            || String(w.app_id ?? "").toLowerCase().includes(q)
                        )
                        if (match) {
                            NiriService.focusWindow(match.id)
                            if (root.closeOnSelect) GlobalStates.overviewOpen = false
                        }
                    }
                }

                Text {
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 18 }
                    visible: lensInput.text.length === 0
                    text: "Orbit Focus Lens — filter windows or ←/→ workspaces..."
                    color: Appearance.colors.colSubtext
                    font.pixelSize: 13
                }
            }

            Rectangle {
                height: 36
                implicitWidth: modeTxt.implicitWidth + 20
                radius: Appearance.rounding.full
                color: Appearance.colors.colLayer2
                Text {
                    id: modeTxt
                    anchors.centerIn: parent
                    text: root.stageMode === "orbital" ? "Orbital" : "Stage"
                    color: Appearance.colors.colPrimary
                    font.pixelSize: 12
                    font.bold: true
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Config.setValue("orbit.stageMode", root.stageMode === "orbital" ? "stage" : "orbital")
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            RowLayout {
                anchors.centerIn: parent
                spacing: 18
                width: Math.min(parent.width, root.screenWorkspaces.length * 320)

                Repeater {
                    model: root.screenWorkspaces
                    delegate: Rectangle {
                        id: wsCard
                        required property var modelData
                        required property int index
                        readonly property bool isCore: modelData.id === root.focusedWs?.id
                        readonly property var wsWindows: root.windowsForWorkspace(modelData.id)
                        readonly property real dist: Math.abs(index - root.focusedIdx)

                        Layout.fillWidth: true
                        Layout.preferredWidth: isCore ? Math.round(420 * root.coreScale) : Math.round(250 * root.satScale)
                        Layout.preferredHeight: root.stageMode === "orbital"
                            ? (isCore ? Math.round(380 * root.coreScale) : Math.round(Math.max(220, 340 - dist * 35) * root.satScale))
                            : 340
                        Layout.alignment: Qt.AlignVCenter
                        radius: Appearance.rounding.large
                        color: Appearance.colors.colLayer1
                        border.width: isCore ? 2 : 1
                        border.color: isCore ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                        opacity: root.filterText.length > 0 && wsWindows.length === 0 ? 0.35 : 1.0

                        Behavior on Layout.preferredWidth {
                            enabled: Appearance.animationsEnabled
                            NumberAnimation { duration: Appearance.animDuration(200); easing.type: Easing.OutCubic }
                        }
                        Behavior on Layout.preferredHeight {
                            enabled: Appearance.animationsEnabled
                            NumberAnimation { duration: Appearance.animDuration(200); easing.type: Easing.OutCubic }
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            RowLayout {
                                visible: root.showLabels
                                Layout.fillWidth: true
                                Text {
                                    text: "Workspace " + (wsCard.modelData.idx ?? "")
                                    color: wsCard.isCore ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                                    font.pixelSize: wsCard.isCore ? 15 : 13
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: wsCard.wsWindows.length + " win"
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 11
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: Appearance.rounding.normal
                                color: Appearance.colors.colLayer0
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    visible: root.showWallpaper && Wallpapers.currentWallpaper.length > 0
                                    source: visible ? ("file://" + Wallpapers.currentWallpaper) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    opacity: 0.25
                                }

                                ColumnLayout {
                                    anchors { fill: parent; margins: 10 }
                                    spacing: 6

                                    Repeater {
                                        model: wsCard.wsWindows.slice(0, 6)
                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true
                                            height: 36
                                            radius: Appearance.rounding.small
                                            color: modelData.is_focused ? Appearance.colors.colLayer2 : Qt.rgba(0, 0, 0, 0.35)
                                            border.width: modelData.is_focused ? 1 : 0
                                            border.color: Appearance.colors.colPrimary

                                            RowLayout {
                                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                                spacing: 8
                                                IconImage { implicitSize: 18; source: root.iconForWindow(modelData) }
                                                Text {
                                                    text: modelData.title || modelData.app_id || "Window"
                                                    color: Appearance.colors.colOnLayer1
                                                    font.pixelSize: 12
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    NiriService.focusWindow(modelData.id)
                                                    if (root.closeOnSelect) GlobalStates.overviewOpen = false
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: wsCard.wsWindows.length === 0
                                        Layout.alignment: Qt.AlignCenter
                                        text: "Empty"
                                        color: Appearance.colors.colSubtext
                                        font.pixelSize: 12
                                    }

                                    Item { Layout.fillHeight: true }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                NiriService.focusWorkspace(wsCard.modelData.idx, wsCard.modelData.output ?? "")
                                if (wsCard.isCore && root.closeOnSelect) GlobalStates.overviewOpen = false
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: shelfRow.implicitWidth + 24
            height: 44
            radius: Appearance.rounding.full
            color: Appearance.colors.colLayer1
            border.width: 1
            border.color: Appearance.colors.colLayer0Border

            RowLayout {
                id: shelfRow
                anchors.centerIn: parent
                spacing: 8

                Repeater {
                    model: [
                        { label: "← Prev", run: () => root.stepWorkspace(-1) },
                        { label: "Next →", run: () => root.stepWorkspace(1) },
                        { label: "Clipboard", run: () => { GlobalStates.overviewOpen = false; GlobalStates.clipboardOpen = true } },
                        { label: "Wallpapers", run: () => { GlobalStates.overviewOpen = false; GlobalStates.wallpaperSwitcherOpen = true } },
                        { label: "Dashboard", run: () => { GlobalStates.overviewOpen = false; GlobalStates.dashboardOpen = true } },
                        { label: "Tools", run: () => { GlobalStates.overviewOpen = false; GlobalStates.overlayOpen = true } }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        height: 30
                        implicitWidth: sTxt.implicitWidth + 18
                        radius: Appearance.rounding.full
                        color: Appearance.colors.colLayer2

                        Text {
                            id: sTxt
                            anchors.centerIn: parent
                            text: modelData.label
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 12
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.run()
                        }
                    }
                }
            }
        }
    }
}
