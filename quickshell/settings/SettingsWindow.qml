pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services
import qs.settings.ui

// Matches user's active iNiR Classic Settings layout (SettingsChrome.qml classic design).
FloatingWindow {
    id: win

    signal closeRequested()

    title: "Settings — entropy-dots"
    implicitWidth: 1240
    implicitHeight: 820
    minimumSize: Qt.size(760, 520)
    color: Appearance.colors.colLayer0
    onClosed: win.closeRequested()

    property string currentKey: "home"
    property string navQuery: ""
    property int selectedResult: 0
    property Item activeNavItem: null

    readonly property var pageLookup: {
        const map = {}
        for (const sec of SettingsPageRegistry.sections)
            for (const p of sec.pages)
                map[p.key] = p
        return map
    }

    readonly property var navOrder: {
        const out = []
        for (const sec of SettingsPageRegistry.sections)
            for (const p of sec.pages) out.push(p.key)
        return out
    }

    readonly property var currentPage: win.pageLookup[win.currentKey] ?? SettingsPageRegistry.sections[0].pages[0]

    readonly property var searchResults: {
        const q = win.navQuery.trim().toLowerCase()
        if (q.length === 0) return []
        const out = []
        const seen = {}
        for (const sec of SettingsPageRegistry.sections) {
            for (const p of sec.pages) {
                if (p.name.toLowerCase().includes(q) || p.desc.toLowerCase().includes(q) || p.key.toLowerCase().includes(q)) {
                    out.push({ key: p.key, icon: p.icon, iconRotation: p.iconRotation ?? 0, label: p.name, sub: sec.label + "  ›  " + p.desc })
                    seen[p.key + "|"] = true
                }
            }
        }
        for (const t of SettingsPageRegistry.searchTopics) {
            if (t.label.toLowerCase().includes(q) || t.section.toLowerCase().includes(q)) {
                const k = t.key + "|" + t.label
                if (!seen[k]) {
                    seen[k] = true
                    const p = win.pageLookup[t.key] ?? ({})
                    out.push({ key: t.key, icon: p.icon ?? "settings", iconRotation: p.iconRotation ?? 0, label: t.label, sub: t.section })
                }
            }
        }
        return out.slice(0, 30)
    }

    function openPage(rawKey: string): void {
        const key = SettingsPageRegistry.resolveKey(rawKey)
        if (win.pageLookup[key])
            win.currentKey = key
        win.navQuery = ""
        searchField.text = ""
    }

    function stepPage(delta: int): void {
        const i = win.navOrder.indexOf(win.currentKey)
        if (i < 0 || win.navOrder.length === 0) return
        win.currentKey = win.navOrder[(i + delta + win.navOrder.length) % win.navOrder.length]
    }

    Component.onCompleted: {
        const req = Quickshell.env("ENTROPY_SETTINGS_PAGE") ?? ""
        if (req.length > 0) win.openPage(req)
    }

    component IconAction: Rectangle {
        id: act
        property string symbol: ""
        signal clicked()
        implicitWidth: 36
        implicitHeight: 36
        radius: 18
        color: actMouse.pressed
            ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colLayer0, 0.14)
            : (actMouse.containsMouse ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colLayer0, 0.08) : "transparent")
        MaterialSymbol {
            anchors.centerIn: parent
            text: act.symbol
            iconSize: 20
            color: Appearance.colors.colOnSurfaceVariant
        }
        MouseArea {
            id: actMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: act.clicked()
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                if (win.navQuery.length > 0) {
                    win.navQuery = ""
                    searchField.text = ""
                } else {
                    win.closeRequested()
                }
                event.accepted = true
            } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F) {
                searchField.forceActiveFocus()
                searchField.selectAll()
                event.accepted = true
            } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_PageDown) {
                win.stepPage(1)
                event.accepted = true
            } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_PageUp) {
                win.stepPage(-1)
                event.accepted = true
            }
        }

        ColumnLayout {
            anchors { fill: parent; margins: 8 }
            spacing: 8

            // ── Classic Top Header: identity (left), search pill (center), actions (right) ──
            Item {
                id: classicHeader
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                Layout.leftMargin: 12
                Layout.rightMargin: 6

                RowLayout {
                    id: identity
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: 210
                    spacing: 9

                    Rectangle {
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 18
                        color: Appearance.colors.colSecondaryContainer
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "person"
                            iconSize: 18
                            color: Appearance.colors.colOnSecondaryContainer
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            Layout.fillWidth: true
                            text: "Settings"
                            font.family: Appearance.fontFamily
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnSurface
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: Quickshell.env("USER") || "entropy"
                            font.family: Appearance.fontFamily
                            font.pixelSize: 11
                            color: Appearance.colors.colOnSurfaceVariant
                            elide: Text.ElideRight
                        }
                    }
                }

                // Centered search pill
                Rectangle {
                    id: searchBox
                    readonly property real side: Math.max(identity.width, classicActions.implicitWidth) + 12
                    readonly property color ctrlBg: Appearance.darkMode
                        ? Appearance.colors.colSurfaceBright
                        : Appearance.colors.colSurfaceContainerHighest
                    width: Math.max(200, Math.min(480, classicHeader.width - 2 * side))
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.round((classicHeader.width - width) / 2)
                    radius: 20
                    color: searchField.activeFocus
                        ? Appearance._mix(Appearance.colors.colOnSurface, ctrlBg, 0.08)
                        : ctrlBg
                    border.width: searchField.activeFocus ? 2 : 0
                    border.color: Appearance.colors.colPrimary

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: searchField.forceActiveFocus()
                    }

                    RowLayout {
                        anchors { fill: parent; leftMargin: 14; rightMargin: 8 }
                        spacing: 10

                        MaterialSymbol {
                            text: "search"
                            iconSize: 20
                            color: Appearance.colors.colOnSurfaceVariant
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            TextInput {
                                id: searchField
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                font.family: Appearance.fontFamily
                                font.pixelSize: 13
                                color: Appearance.colors.colOnSurface
                                clip: true
                                onTextChanged: {
                                    win.navQuery = text
                                    win.selectedResult = 0
                                }
                                Keys.onPressed: event => {
                                    if (event.key === Qt.Key_Down) {
                                        win.selectedResult = Math.min(win.selectedResult + 1, win.searchResults.length - 1)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Up) {
                                        win.selectedResult = Math.max(win.selectedResult - 1, 0)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        if (win.searchResults.length > 0)
                                            win.openPage(win.searchResults[Math.max(0, win.selectedResult)].key)
                                        event.accepted = true
                                    }
                                }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                elide: Text.ElideRight
                                visible: searchField.text.length === 0
                                text: "Search settings"
                                font.family: Appearance.fontFamily
                                font.pixelSize: 13
                                color: Appearance.colors.colOnSurfaceVariant
                            }
                        }

                        Row {
                            visible: searchField.text.length === 0 && !searchField.activeFocus && searchBox.width > 240
                            spacing: 3
                            Repeater {
                                model: ["Ctrl", "F"]
                                delegate: Rectangle {
                                    required property string modelData
                                    implicitWidth: capTxt.implicitWidth + 10
                                    implicitHeight: 20
                                    radius: 5
                                    color: Appearance.colors.colLayer0
                                    border.width: 1
                                    border.color: Appearance.colors.colOutlineVariant
                                    Text {
                                        id: capTxt
                                        anchors.centerIn: parent
                                        text: modelData
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: 10
                                        font.weight: Font.Medium
                                        color: Appearance.colors.colOnSurfaceVariant
                                    }
                                }
                            }
                        }

                        IconAction {
                            visible: searchField.text.length > 0
                            symbol: "close"
                            onClicked: {
                                searchField.text = ""
                                searchField.forceActiveFocus()
                            }
                        }
                    }
                }

                RowLayout {
                    id: classicActions
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 4

                    IconAction {
                        symbol: Appearance.darkMode ? "light_mode" : "dark_mode"
                        onClicked: ThemeService.setDarkMode(!Appearance.darkMode)
                    }
                    IconAction {
                        symbol: "refresh"
                        onClicked: Quickshell.execDetached(["entropy", "ipc", "theme", "reload"])
                    }
                    IconAction {
                        symbol: "lock"
                        onClicked: Quickshell.execDetached(["entropy", "ipc", "lock", "activate"])
                    }
                }
            }

            // ── Body: Slim Classic Left Rail + Bordered Right Content Panel ──
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Item {
                    id: navPane
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.min(win.width * 0.34, 192)

                    Flickable {
                        id: navFlick
                        anchors { fill: parent; margins: 4 }
                        contentWidth: width
                        contentHeight: navColumn.implicitHeight + 16
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        // Sliding spring pill indicator behind the selected nav item (exact classic behavior)
                        Rectangle {
                            id: classicIndicator
                            readonly property real targetY: win.activeNavItem ? (win.activeNavItem.y + win.activeNavItem.parent.y) : 0
                            visible: win.activeNavItem !== null
                            z: -1
                            x: 0
                            width: navColumn.width
                            height: win.activeNavItem ? win.activeNavItem.height : 0
                            radius: height / 2
                            color: Appearance.colors.colPrimaryContainer
                            y: targetY
                            Behavior on y {
                                enabled: Appearance.animationsEnabled && classicIndicator.visible
                                SpringAnimation { spring: 4.5; damping: 0.32; epsilon: 0.25 }
                            }
                        }

                        ColumnLayout {
                            id: navColumn
                            width: navFlick.width
                            spacing: 0

                            Repeater {
                                model: SettingsPageRegistry.sections
                                delegate: ColumnLayout {
                                    id: navGroup
                                    required property var modelData
                                    required property int index
                                    Layout.fillWidth: true
                                    spacing: 0

                                    // ALL-CAPS accent section label (v2.33 classic style)
                                    Text {
                                        Layout.fillWidth: true
                                        Layout.leftMargin: 12
                                        Layout.topMargin: navGroup.index === 0 ? 2 : 12
                                        Layout.bottomMargin: 4
                                        text: navGroup.modelData.label.toUpperCase()
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        font.letterSpacing: 1.1
                                        color: Appearance.colors.colPrimary
                                        opacity: 0.85
                                        elide: Text.ElideRight
                                    }

                                    Repeater {
                                        model: navGroup.modelData.pages
                                        delegate: Rectangle {
                                            id: navItem
                                            required property var modelData
                                            readonly property bool current: win.currentKey === modelData.key

                                            Layout.fillWidth: true
                                            implicitHeight: 34
                                            radius: 17
                                            color: !current && navMouse.containsMouse
                                                ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colLayer0, 0.08)
                                                : "transparent"

                                            onCurrentChanged: if (current) win.activeNavItem = navItem
                                            Component.onCompleted: if (current) win.activeNavItem = navItem
                                            Component.onDestruction: if (win.activeNavItem === navItem) win.activeNavItem = null

                                            RowLayout {
                                                anchors { fill: parent; leftMargin: 12; rightMargin: 10 }
                                                spacing: 10

                                                MaterialSymbol {
                                                    text: navItem.modelData.icon
                                                    iconSize: 18
                                                    rotation: navItem.modelData.iconRotation ?? 0
                                                    color: navItem.current ? Appearance.colors.colPrimary : Appearance.colors.colOnSurfaceVariant
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: navItem.modelData.name
                                                    font.family: Appearance.fontFamily
                                                    font.pixelSize: 13
                                                    font.weight: navItem.current ? Font.Medium : Font.Normal
                                                    color: navItem.current ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnSurfaceVariant
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            MouseArea {
                                                id: navMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: win.openPage(navItem.modelData.key)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Right Content Panel (bordered card containing 48px header + hairline + scrollable page)
                Rectangle {
                    id: contentPane
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Math.max(8, Appearance.rounding.normal)
                    color: Appearance.colors.colSurfaceContainerLow
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border
                    clip: true

                    // Top 48px classic header row + hairline
                    Item {
                        id: pageHeader
                        anchors { left: parent.left; right: parent.right; top: parent.top }
                        height: 48

                        RowLayout {
                            anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
                            spacing: 10

                            Rectangle {
                                implicitWidth: 28
                                implicitHeight: 28
                                radius: 9
                                color: Appearance.colors.colSecondaryContainer
                                MaterialSymbol {
                                    anchors.centerIn: parent
                                    text: win.navQuery.trim().length > 0 ? "search" : win.currentPage.icon
                                    iconSize: 16
                                    fill: 1
                                    rotation: win.navQuery.trim().length > 0 ? 0 : (win.currentPage.iconRotation ?? 0)
                                    color: Appearance.colors.colOnSecondaryContainer
                                }
                            }

                            Text {
                                text: win.navQuery.trim().length > 0 ? "Search" : win.currentPage.name
                                font.family: Appearance.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: Appearance.colors.colOnSurface
                            }

                            Text {
                                Layout.fillWidth: true
                                text: win.navQuery.trim().length > 0
                                    ? (win.searchResults.length > 0
                                        ? win.searchResults.length + " settings match \"" + win.navQuery.trim() + "\""
                                        : "Nothing matches \"" + win.navQuery.trim() + "\"")
                                    : win.currentPage.desc
                                font.family: Appearance.fontFamily
                                font.pixelSize: 12
                                color: Appearance.colors.colOnSurfaceVariant
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            anchors { bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
                            height: 1
                            color: Appearance.colors.colOutlineVariant
                            opacity: 0.5
                        }
                    }

                    // Active Page Host (no visible scrollbars)
                    Flickable {
                        id: pageFlick
                        visible: win.navQuery.trim().length === 0
                        anchors { top: pageHeader.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
                        contentWidth: width
                        contentHeight: pageContainer.implicitHeight + 48
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Item {
                            id: pageContainer
                            x: 16
                            y: 12
                            width: Math.min(1180, pageFlick.width - 32)
                            implicitHeight: pageLoader.implicitHeight

                            Loader {
                                id: pageLoader
                                width: parent.width
                                source: Qt.resolvedUrl(win.currentPage.source)
                            }
                        }
                    }

                    // Classic search results list
                    ListView {
                        id: resultsList
                        visible: win.navQuery.trim().length > 0
                        anchors { top: pageHeader.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; margins: 16; topMargin: 12 }
                        clip: true
                        spacing: 4
                        model: win.searchResults
                        currentIndex: win.selectedResult
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: resRow
                            required property var modelData
                            required property int index
                            readonly property bool selected: index === win.selectedResult

                            width: resultsList.width
                            height: 52
                            radius: 10
                            color: selected
                                ? Appearance.colors.colSecondaryContainer
                                : (resMouse.containsMouse ? Appearance.colors.colLayer2 : Appearance.colors.colLayer1)
                            border.width: 1
                            border.color: selected ? "transparent" : Appearance.colors.colLayer0Border

                            RowLayout {
                                anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                                spacing: 14

                                MaterialSymbol {
                                    text: resRow.modelData.icon
                                    iconSize: 20
                                    rotation: resRow.modelData.iconRotation ?? 0
                                    color: resRow.selected ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        Layout.fillWidth: true
                                        text: resRow.modelData.label
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: 13
                                        color: resRow.selected ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnSurface
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: resRow.modelData.sub
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: 12
                                        color: Appearance.colors.colOnSurfaceVariant
                                        elide: Text.ElideRight
                                    }
                                }

                                MaterialSymbol {
                                    visible: resRow.selected
                                    text: "keyboard_return"
                                    iconSize: 18
                                    color: Appearance.colors.colOnSecondaryContainer
                                }
                            }

                            MouseArea {
                                id: resMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: win.selectedResult = resRow.index
                                onClicked: win.openPage(resRow.modelData.key)
                            }
                        }
                    }
                }
            }
        }
    }
}
