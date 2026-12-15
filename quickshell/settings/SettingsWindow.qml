pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.settings.ui

FloatingWindow {
    id: win

    signal closeRequested()

    title: "Settings — entropy-dots"
    implicitWidth: 1040
    implicitHeight: 740
    color: Appearance.colors.colLayer0
    onClosed: win.closeRequested()

    property string currentKey: "home"
    property string navQuery: ""

    Component.onCompleted: {
        const req = Quickshell.env("ENTROPY_SETTINGS_PAGE") ?? ""
        if (req.length > 0) win.currentKey = req
    }

    readonly property var filteredSections: {
        const q = win.navQuery.trim().toLowerCase()
        if (q.length === 0) return SettingsPageRegistry.sections
        const out = []
        for (const sec of SettingsPageRegistry.sections) {
            const pages = sec.pages.filter(p =>
                p.name.toLowerCase().includes(q)
                || p.desc.toLowerCase().includes(q)
                || p.key.toLowerCase().includes(q)
            )
            if (pages.length > 0) out.push({ label: sec.label, pages: pages })
        }
        return out
    }

    readonly property var currentPage: {
        for (const sec of SettingsPageRegistry.sections) {
            for (const p of sec.pages) {
                if (p.key === win.currentKey) return p
            }
        }
        return SettingsPageRegistry.sections[0].pages[0]
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar navigation rail
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 260
            color: Appearance.colors.colLayer1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                // Top header + search
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 6
                    spacing: 8
                    MaterialSymbol { text: "tune"; iconSize: 20; color: Appearance.colors.colPrimary; fill: 1 }
                    Text {
                        text: "entropy-dots"
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: 15
                        font.bold: true
                        Layout.fillWidth: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: Appearance.rounding.full
                    color: Appearance.colors.colLayer2
                    border.width: 1
                    border.color: navSearch.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border

                    RowLayout {
                        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                        spacing: 8
                        MaterialSymbol { text: "search"; iconSize: 16; color: Appearance.colors.colSubtext }

                        Item {
                            Layout.fillWidth: true
                            height: parent.height
                            TextInput {
                                id: navSearch
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 13
                                text: win.navQuery
                                onTextChanged: win.navQuery = text
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: navSearch.text.length === 0
                                text: "Search settings..."
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 12
                            }
                        }
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: availableWidth
                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    ColumnLayout {
                        width: parent.width
                        spacing: 14

                        Repeater {
                            model: win.filteredSections
                            delegate: ColumnLayout {
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 4

                                Text {
                                    Layout.leftMargin: 8
                                    text: modelData.label.toUpperCase()
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                Repeater {
                                    model: modelData.pages
                                    delegate: Rectangle {
                                        id: navItem
                                        required property var modelData
                                        readonly property bool selected: win.currentKey === modelData.key
                                        Layout.fillWidth: true
                                        height: 38
                                        radius: Appearance.rounding.full
                                        color: selected
                                            ? Appearance.colors.colLayer2
                                            : (navMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.04) : "transparent")

                                        RowLayout {
                                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                            spacing: 10

                                            MaterialSymbol {
                                                text: navItem.modelData.icon
                                                iconSize: 18
                                                fill: navItem.selected ? 1 : 0
                                                color: navItem.selected ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                                            }
                                            Text {
                                                text: navItem.modelData.name
                                                color: navItem.selected ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                                                font.pixelSize: 13
                                                font.bold: navItem.selected
                                                Layout.fillWidth: true
                                                elide: Text.ElideRight
                                            }
                                        }

                                        MouseArea {
                                            id: navMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: win.currentKey = navItem.modelData.key
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Main content pane
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Appearance.colors.colLayer0

            ScrollView {
                anchors.fill: parent
                anchors.margins: 28
                contentWidth: availableWidth
                ScrollBar.vertical.policy: ScrollBar.AlwaysOff
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                ColumnLayout {
                    width: parent.width
                    spacing: 16

                    RowLayout {
                        spacing: 12
                        MaterialSymbol {
                            text: win.currentPage.icon
                            iconSize: 28
                            fill: 1
                            color: Appearance.colors.colPrimary
                        }
                        ColumnLayout {
                            spacing: 2
                            Text {
                                text: win.currentPage.name
                                color: Appearance.colors.colOnLayer0
                                font.pixelSize: 22
                                font.bold: true
                            }
                            Text {
                                text: win.currentPage.desc
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 13
                            }
                        }
                    }

                    Loader {
                        id: pageLoader
                        Layout.fillWidth: true
                        source: Qt.resolvedUrl(win.currentPage.source)
                    }
                }
            }
        }
    }
}
