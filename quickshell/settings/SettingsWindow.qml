pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services
import qs.settings.ui

// iNiR Material 3 Expressive two-pane Settings window (cleaned of shell-family/mascot/hub bloat).
FloatingWindow {
    id: win

    signal closeRequested()

    title: "Settings — entropy-dots"
    implicitWidth: 1240
    implicitHeight: 820
    minimumSize: Qt.size(760, 520)
    color: Appearance.colors.colSurfaceContainerLow
    onClosed: win.closeRequested()

    property string currentKey: "home"
    property string navQuery: ""
    property int selectedResult: 0

    readonly property var pageLookup: {
        const map = {}
        const sections = SettingsPageRegistry.sections
        const lastGroup = Math.max(1, sections.length - 1)
        for (let g = 0; g < sections.length; ++g) {
            const tone = Appearance._mix(Appearance.colors.colPrimary, Appearance.colors.colTertiary, g / lastGroup)
            // High-tone pastel circle + deep tonal glyph (matches M3 atTone 80/88 & 18)
            const badgeBg = Appearance._mix("#ffffff", tone, Appearance.darkMode ? 0.58 : 0.70)
            const badgeFg = Appearance._mix("#111318", tone, 0.78)
            for (const p of sections[g].pages)
                map[p.key] = Object.assign({ badgeBg: badgeBg, badgeFg: badgeFg }, p)
        }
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
                    out.push({ key: p.key, label: p.name, sub: sec.label + "  ›  " + p.desc })
                    seen[p.key + "|"] = true
                }
            }
        }
        for (const t of SettingsPageRegistry.searchTopics) {
            if (t.label.toLowerCase().includes(q) || t.section.toLowerCase().includes(q)) {
                const k = t.key + "|" + t.label
                if (!seen[k]) {
                    seen[k] = true
                    out.push({ key: t.key, label: t.label, sub: t.section })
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

    component PageBadge: Rectangle {
        id: badge
        property string pageKey: ""
        property int size: 28
        readonly property var info: win.pageLookup[pageKey] ?? ({})
        implicitWidth: size
        implicitHeight: size
        radius: size / 2
        color: info.badgeBg ?? Appearance.colors.colPrimaryContainer
        MaterialSymbol {
            anchors.centerIn: parent
            text: badge.info.icon ?? "settings"
            iconSize: Math.round(badge.size * 0.56)
            fill: 1
            rotation: badge.info.iconRotation ?? 0
            color: badge.info.badgeFg ?? Appearance.colors.colOnPrimaryContainer
        }
    }

    component IconAction: Rectangle {
        id: act
        property string symbol: ""
        signal clicked()
        implicitWidth: 36
        implicitHeight: 36
        radius: 18
        color: actMouse.pressed
            ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colSurfaceContainerLow, 0.14)
            : (actMouse.containsMouse ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colSurfaceContainerLow, 0.08) : "transparent")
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

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ── Left M3 Expressive Nav Pane ──
            Item {
                Layout.fillHeight: true
                Layout.preferredWidth: Math.min(win.width * 0.38, 280)

                ColumnLayout {
                    anchors {
                        fill: parent
                        leftMargin: 12
                        rightMargin: 8
                        topMargin: 14
                        bottomMargin: 8
                    }
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 12
                        spacing: 4

                        Text {
                            Layout.fillWidth: true
                            text: "Settings"
                            font.family: Appearance.fontFamily
                            font.pixelSize: Math.round(22 * Appearance.uiScale)
                            color: Appearance.colors.colOnSurface
                            elide: Text.ElideRight
                        }

                        IconAction {
                            symbol: Appearance.darkMode ? "light_mode" : "dark_mode"
                            onClicked: ThemeService.setDarkMode(!Appearance.darkMode)
                        }
                        IconAction {
                            symbol: "refresh"
                            onClicked: Quickshell.execDetached(["entropy", "ipc", "theme", "reload"])
                        }
                    }

                    // Search bar pill with Ctrl+F keycaps
                    Rectangle {
                        id: searchBox
                        Layout.fillWidth: true
                        height: 44
                        radius: 22
                        readonly property color ctrlBg: Appearance.darkMode
                            ? Appearance.colors.colSurfaceBright
                            : Appearance.colors.colSurfaceContainerHighest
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
                                visible: searchField.text.length === 0 && !searchField.activeFocus && searchBox.width > 210
                                spacing: 3
                                Repeater {
                                    model: ["Ctrl", "F"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        implicitWidth: capTxt.implicitWidth + 10
                                        implicitHeight: 20
                                        radius: 5
                                        color: Appearance.colors.colSurfaceContainerLow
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

                    // Segmented navigation rail (no visible scrollbar)
                    Flickable {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        contentWidth: width
                        contentHeight: navColumn.implicitHeight + 16
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id: navColumn
                            width: parent.width
                            spacing: 0

                            Repeater {
                                model: SettingsPageRegistry.sections
                                delegate: ColumnLayout {
                                    id: navGroup
                                    required property var modelData
                                    required property int index
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.leftMargin: 16
                                        Layout.topMargin: navGroup.index === 0 ? 2 : 14
                                        Layout.bottomMargin: 4
                                        text: navGroup.modelData.label
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: Appearance.colors.colOnSurfaceVariant
                                        elide: Text.ElideRight
                                    }

                                    Repeater {
                                        model: navGroup.modelData.pages
                                        delegate: Rectangle {
                                            id: navItem
                                            required property var modelData
                                            required property int index
                                            readonly property bool selected: win.currentKey === modelData.key
                                            readonly property bool first: index === 0
                                            readonly property bool last: index === navGroup.modelData.pages.length - 1
                                            readonly property int outerR: Math.min(20, Math.round(20 * Appearance.roundingScale))
                                            readonly property int innerR: Math.min(outerR, Math.max(2, Math.round(4 * Appearance.roundingScale)))
                                            readonly property color baseBg: Appearance.colors.colSurfaceContainerHigh

                                            Layout.fillWidth: true
                                            implicitHeight: 42
                                            topLeftRadius: selected ? 21 : (first ? outerR : innerR)
                                            topRightRadius: topLeftRadius
                                            bottomLeftRadius: selected ? 21 : (last ? outerR : innerR)
                                            bottomRightRadius: bottomLeftRadius
                                            color: selected
                                                ? Appearance.colors.colSecondaryContainer
                                                : (navMouse.containsMouse ? Appearance._mix(Appearance.colors.colOnSurface, baseBg, 0.08) : baseBg)

                                            Behavior on topLeftRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                            Behavior on bottomLeftRadius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                            Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 120 } }

                                            RowLayout {
                                                anchors { fill: parent; leftMargin: 8; rightMargin: 12 }
                                                spacing: 12

                                                PageBadge {
                                                    pageKey: navItem.modelData.key
                                                    size: 28
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: navItem.modelData.name
                                                    font.family: Appearance.fontFamily
                                                    font.pixelSize: 13
                                                    font.weight: navItem.selected ? Font.Medium : Font.Normal
                                                    color: navItem.selected
                                                        ? Appearance.colors.colOnSecondaryContainer
                                                        : Appearance.colors.colOnSurface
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
            }

            // ── Main Content Pane ──
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                ColumnLayout {
                    id: pageHeader
                    anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 32; rightMargin: 32; topMargin: 20 }
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: win.navQuery.trim().length > 0 ? "Search" : win.currentPage.name
                        font.family: Appearance.fontFamily
                        font.pixelSize: Math.round(28 * Appearance.uiScale)
                        color: Appearance.colors.colOnSurface
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: win.navQuery.trim().length > 0
                            ? (win.searchResults.length > 0
                                ? win.searchResults.length + " settings match \"" + win.navQuery.trim() + "\""
                                : "Nothing matches \"" + win.navQuery.trim() + "\"")
                            : win.currentPage.desc
                        font.family: Appearance.fontFamily
                        font.pixelSize: 13
                        color: Appearance.colors.colOnSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                // Active Page Host
                Flickable {
                    id: pageFlick
                    visible: win.navQuery.trim().length === 0
                    anchors { top: pageHeader.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; topMargin: 12 }
                    contentWidth: width
                    contentHeight: pageContainer.implicitHeight + 56
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    readonly property real marginX: width > 600 ? 24 : 16

                    Item {
                        id: pageContainer
                        x: pageFlick.marginX
                        y: 8
                        width: Math.min(860, pageFlick.width - pageFlick.marginX * 2)
                        implicitHeight: pageLoader.implicitHeight

                        Loader {
                            id: pageLoader
                            width: parent.width
                            source: Qt.resolvedUrl(win.currentPage.source)
                        }
                    }
                }

                // Live Search Results
                ListView {
                    id: resultsList
                    visible: win.navQuery.trim().length > 0
                    anchors {
                        top: pageHeader.bottom
                        left: parent.left
                        bottom: parent.bottom
                        leftMargin: 32
                        topMargin: 14
                    }
                    width: Math.min(parent.width - 64, 860)
                    clip: true
                    spacing: 2
                    model: win.searchResults
                    currentIndex: win.selectedResult
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: resRow
                        required property var modelData
                        required property int index
                        readonly property bool selected: index === win.selectedResult
                        readonly property int outerR: 20
                        readonly property int innerR: 4

                        width: resultsList.width
                        height: 56
                        topLeftRadius: index === 0 ? outerR : innerR
                        topRightRadius: topLeftRadius
                        bottomLeftRadius: index === win.searchResults.length - 1 ? outerR : innerR
                        bottomRightRadius: bottomLeftRadius
                        color: selected
                            ? Appearance.colors.colSecondaryContainer
                            : (resMouse.containsMouse
                                ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colSurfaceContainerHigh, 0.08)
                                : Appearance.colors.colSurfaceContainerHigh)

                        RowLayout {
                            anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                            spacing: 16

                            PageBadge { pageKey: resRow.modelData.key; size: 32 }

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
                                iconSize: 20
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
