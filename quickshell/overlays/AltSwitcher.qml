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

    property int selectedIndex: 0

    function step(delta: int): void {
        const count = NiriService.windows.length
        if (count === 0) return
        if (!GlobalStates.altSwitcherOpen) {
            selectedIndex = count > 1 ? 1 : 0
            GlobalStates.altSwitcherOpen = true
        } else {
            selectedIndex = (selectedIndex + delta + count) % count
        }
    }

    function commit(): void {
        const w = NiriService.windows[selectedIndex]
        GlobalStates.altSwitcherOpen = false
        if (w) NiriService.focusWindow(w.id)
    }

    function iconFor(w): string {
        const appId = String(w?.app_id ?? "")
        const entry = appId ? (DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId)) : null
        return entry?.icon ? Quickshell.iconPath(entry.icon, "application-x-executable") : Quickshell.iconPath("application-x-executable")
    }

    LazyLoader {
        active: GlobalStates.altSwitcherOpen && NiriService.windows.length > 0

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-alt-switcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
                focus: true
                Keys.onEscapePressed: GlobalStates.altSwitcherOpen = false
                Keys.onReturnPressed: root.commit()
                Keys.onLeftPressed: root.step(-1)
                Keys.onRightPressed: root.step(1)
                Keys.onTabPressed: root.step(1)

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.altSwitcherOpen = false
                }

                Rectangle {
                    anchors.centerIn: parent
                    implicitWidth: Math.min(parent.width - 80, row.implicitWidth + 32)
                    height: 112
                    radius: Appearance.rounding.large
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    RowLayout {
                        id: row
                        anchors.centerIn: parent
                        spacing: 10

                        Repeater {
                            model: NiriService.windows.slice(0, 12)
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool selected: index === root.selectedIndex
                                width: 96
                                height: 86
                                radius: Appearance.rounding.normal
                                color: selected ? Appearance.colors.colLayer2 : "transparent"
                                border.width: selected ? 2 : 0
                                border.color: Appearance.colors.colPrimary

                                ColumnLayout {
                                    anchors { fill: parent; margins: 8 }
                                    spacing: 6
                                    IconImage {
                                        Layout.alignment: Qt.AlignHCenter
                                        implicitSize: 36
                                        source: root.iconFor(modelData)
                                    }
                                    Text {
                                        text: modelData.title || modelData.app_id || "Window"
                                        color: Appearance.colors.colOnLayer1
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        Layout.fillWidth: true
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.selectedIndex = index
                                        root.commit()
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
