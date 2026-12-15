pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

// Skew parallelogram wallpaper switcher modeled after iNiR WallpaperSkewView + slanted chrome.
PanelWindow {
    id: win

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "quickshell:entropy-wallpaper-switcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    property string query: ""
    property bool searchOpen: false
    property int _wheelAccum: 0

    // Deck proportions (matched to iNiR WallpaperSkewView screenshot)
    readonly property int baseSliceWidth: Config.options?.wallpaper?.skew?.sliceWidth ?? 135
    readonly property int baseExpandedWidth: Config.options?.wallpaper?.skew?.expandedWidth ?? 924
    readonly property int baseCardHeight: Config.options?.wallpaper?.skew?.cardHeight ?? 520
    readonly property int baseSkewExtent: Config.options?.wallpaper?.skew?.skewExtent ?? 35
    readonly property real skewScale: Math.max(0.45, Math.min(0.9,
        win.height > 0 ? win.height * 0.34 / 520 : 0.65,
        win.width > 96 ? (win.width - 96) / Math.max(1, baseExpandedWidth) : 0.65))
    readonly property int sliceWidth: Math.round(baseSliceWidth * skewScale)
    readonly property int expandedCardWidth: Math.round(baseExpandedWidth * skewScale)
    readonly property int cardHeight: Math.round(baseCardHeight * skewScale)
    readonly property int skewExtent: Math.round(baseSkewExtent * skewScale)
    readonly property int sliceSpacing: Math.round(-22 * skewScale)
    readonly property int deckWidth: Math.min(win.width, Math.round(expandedCardWidth + 11 * (sliceWidth + sliceSpacing)))

    property var items: []
    property var folderItems: []

    function _rebuildLists(): void {
        const q = win.query.trim().toLowerCase()
        const imgs = []
        const dirs = []
        for (let i = 0; i < folderModel.count; ++i) {
            const name = String(folderModel.get(i, "fileName") ?? "")
            const path = String(folderModel.get(i, "filePath") ?? "")
            if (!name || !path) continue
            const isDir = Boolean(folderModel.get(i, "fileIsDir") ?? false)
            if (isDir) {
                dirs.push({ name: name, path: path })
            } else if (q.length === 0 || name.toLowerCase().includes(q)) {
                imgs.push({ name: name, path: path })
            }
        }
        win.items = imgs
        win.folderItems = dirs
        if (imgs.length > 0) {
            const cur = Wallpapers.currentWallpaper
            const matchIdx = cur.length > 0 ? imgs.findIndex(it => it.path === cur) : -1
            skewList.currentIndex = matchIdx >= 0 ? matchIdx : Math.max(0, Math.min(skewList.currentIndex, imgs.length - 1))
            Qt.callLater(() => {
                if (skewList.count > 0 && skewList.currentIndex >= 0)
                    skewList.positionViewAtIndex(skewList.currentIndex, ListView.Center)
            })
        } else {
            skewList.currentIndex = -1
        }
    }

    Component.onCompleted: win._rebuildLists()
    onQueryChanged: win._rebuildLists()

    readonly property string focusedPath: (skewList.currentIndex >= 0 && skewList.currentIndex < items.length)
        ? items[skewList.currentIndex].path
        : Wallpapers.currentWallpaper

    // Breadcrumb trail for the bottom slanted chrome
    readonly property var crumbs: {
        const clean = Wallpapers.folder.replace(/\/+$/, "") || "/"
        const home = Wallpapers.homeDir.replace(/\/+$/, "")
        const underHome = home.length > 0 && (clean === home || clean.startsWith(home + "/"))
        const base = underHome ? home : ""
        const parts = clean.substring(base.length).split("/").filter(Boolean)
        const out = [{ name: "", icon: underHome ? "home" : "hard_drive", path: base || "/" }]
        const start = Math.max(0, parts.length - 3)
        let acc = base
        for (let i = 0; i < parts.length; ++i) {
            acc += "/" + parts[i]
            if (i === start - 1)
                out.push({ name: "…", icon: "", path: acc })
            else if (i >= start)
                out.push({ name: parts[i], icon: "", path: acc })
        }
        return out
    }

    component SlantChip: Item {
        id: chip
        property string label: ""
        property string icon: ""
        property bool active: false
        property bool muted: false
        signal clicked()

        readonly property int slant: Math.round(height * 0.3)
        readonly property color bg: active
            ? Appearance.colors.colPrimary
            : (chipMouse.containsMouse ? Appearance.colors.colLayer2 : Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, muted ? 0.65 : 0.88))
        readonly property color fg: active ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer1

        implicitHeight: 34
        implicitWidth: chipRow.implicitWidth + slant + 24

        Shape {
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: chip.bg
                strokeColor: "transparent"
                startX: chip.slant; startY: 0
                PathLine { x: chip.width; y: 0 }
                PathLine { x: chip.width - chip.slant; y: chip.height }
                PathLine { x: 0; y: chip.height }
                PathLine { x: chip.slant; y: 0 }
            }
        }

        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: 6
            Text {
                visible: chip.icon.length > 0
                anchors.verticalCenter: parent.verticalCenter
                text: chip.icon
                color: chip.fg
                font { family: "Material Symbols Rounded"; pixelSize: 16 }
            }
            Text {
                visible: chip.label.length > 0
                anchors.verticalCenter: parent.verticalCenter
                text: chip.label
                color: chip.fg
                font { family: Appearance.fontFamily; pixelSize: 12; weight: chip.active ? Font.DemiBold : Font.Medium }
            }
        }

        MouseArea {
            id: chipMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.clicked()
        }
    }

    Item {
        id: keyRoot
        anchors.fill: parent
        focus: true

        // FolderListModel must live inside an Item (not a Singleton) so Qt updates status/count.
        FolderListModel {
            id: folderModel
            folder: "file://" + Wallpapers.folder
            nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
            showDirs: true
            showDotAndDotDot: false
            showDirsFirst: true
            sortField: FolderListModel.Time
            onCountChanged: win._rebuildLists()
            onStatusChanged: if (status === FolderListModel.Ready) win._rebuildLists()
            onFolderChanged: win._rebuildLists()
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Slash || ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F)) {
                win.searchOpen = true
                searchField.forceActiveFocus()
                event.accepted = true
                return
            }
            switch (event.key) {
            case Qt.Key_Escape:
                if (win.searchOpen || win.query.length > 0) {
                    win.query = ""
                    searchField.text = ""
                    win.searchOpen = false
                    keyRoot.forceActiveFocus()
                } else {
                    GlobalStates.wallpaperSwitcherOpen = false
                }
                break
            case Qt.Key_Left:
            case Qt.Key_H:
                if (event.modifiers & (Qt.AltModifier | Qt.ControlModifier))
                    Wallpapers.navigateUp()
                else if (skewList.currentIndex > 0)
                    skewList.currentIndex--
                break
            case Qt.Key_Right:
            case Qt.Key_L:
                if (skewList.currentIndex + 1 < skewList.count)
                    skewList.currentIndex++
                break
            case Qt.Key_Home:
                if (skewList.count > 0) skewList.currentIndex = 0
                break
            case Qt.Key_End:
                if (skewList.count > 0) skewList.currentIndex = skewList.count - 1
                break
            case Qt.Key_Backspace:
                if (event.modifiers & (Qt.AltModifier | Qt.ControlModifier))
                    Wallpapers.navigateUp()
                break
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (skewList.currentIndex >= 0 && skewList.currentIndex < win.items.length) {
                    Wallpapers.apply(win.items[skewList.currentIndex].path)
                    GlobalStates.wallpaperSwitcherOpen = false
                }
                break
            default:
                return
            }
            event.accepted = true
        }

        // Full-screen crisp live wallpaper preview
        Image {
            anchors.fill: parent
            visible: win.focusedPath.length > 0
            source: visible ? ("file://" + win.focusedPath) : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
        }

        // Subtle fallback backdrop only when no image is focused yet
        Rectangle {
            anchors.fill: parent
            visible: win.focusedPath.length === 0
            color: Qt.rgba(Appearance.colors.colLayer0.r, Appearance.colors.colLayer0.g, Appearance.colors.colLayer0.b, 0.85)
        }

        MouseArea {
            anchors.fill: parent
            onClicked: GlobalStates.wallpaperSwitcherOpen = false
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                const d = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
                win._wheelAccum += d
                const step = Math.trunc(win._wheelAccum / 120)
                if (step === 0) return
                win._wheelAccum -= step * 120
                if (skewList.count <= 0) return
                skewList.currentIndex = Math.max(0, Math.min(skewList.count - 1, skewList.currentIndex - step))
            }
        }

        // Bottom slanted chrome row (breadcrumbs + subfolders + `/` search)
        Item {
            id: chromeRow
            anchors {
                bottom: parent.bottom
                bottomMargin: 28
                horizontalCenter: parent.horizontalCenter
            }
            width: Math.min(parent.width - 64, Math.max(win.expandedCardWidth + win.sliceWidth * 2, win.deckWidth - win.sliceWidth * 3))
            height: 36

            MouseArea { anchors.fill: parent }

            Row {
                id: crumbRow
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                spacing: 4

                SlantChip {
                    visible: Wallpapers.folder !== Wallpapers.defaultFolder
                    icon: "wallpaper"
                    onClicked: Wallpapers.setFolder(Wallpapers.defaultFolder)
                }

                Repeater {
                    model: win.crumbs
                    delegate: SlantChip {
                        required property var modelData
                        required property int index
                        icon: modelData.icon
                        label: modelData.name
                        active: index === win.crumbs.length - 1
                        onClicked: if (!active) Wallpapers.setFolder(modelData.path)
                    }
                }
            }

            ListView {
                visible: win.folderItems.length > 0
                anchors {
                    left: crumbRow.right; leftMargin: 12
                    right: searchChip.left; rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                height: parent.height
                orientation: ListView.Horizontal
                spacing: 4
                clip: true
                model: win.folderItems
                delegate: SlantChip {
                    required property var modelData
                    muted: true
                    icon: "folder"
                    label: modelData.name
                    onClicked: Wallpapers.setFolder(modelData.path)
                }
            }

            // Expandable slanted search chip
            Item {
                id: searchChip
                readonly property bool open: win.searchOpen || win.query.length > 0
                readonly property int slant: Math.round(height * 0.3)
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                height: 34
                width: open ? 240 : (36 + slant)

                Behavior on width { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                Shape {
                    anchors.fill: parent
                    antialiasing: true
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, 0.90)
                        strokeColor: "transparent"
                        startX: searchChip.slant; startY: 0
                        PathLine { x: searchChip.width; y: 0 }
                        PathLine { x: searchChip.width - searchChip.slant; y: searchChip.height }
                        PathLine { x: 0; y: searchChip.height }
                        PathLine { x: searchChip.slant; y: 0 }
                    }
                }

                Text {
                    id: sIcon
                    anchors.verticalCenter: parent.verticalCenter
                    x: searchChip.open ? searchChip.slant + 10 : (parent.width - width) / 2
                    text: "search"
                    color: Appearance.colors.colOnLayer1
                    font { family: "Material Symbols Rounded"; pixelSize: 17 }
                }

                TextInput {
                    id: searchField
                    visible: searchChip.open
                    anchors {
                        left: sIcon.right; leftMargin: 6
                        right: parent.right; rightMargin: searchChip.slant + 10
                        verticalCenter: parent.verticalCenter
                    }
                    color: Appearance.colors.colOnLayer1
                    font { family: Appearance.fontFamily; pixelSize: 12 }
                    clip: true
                    text: win.query
                    onTextChanged: win.query = text
                    onActiveFocusChanged: if (!activeFocus && text.length === 0) win.searchOpen = false
                    Keys.onEscapePressed: {
                        win.query = ""
                        text = ""
                        win.searchOpen = false
                        keyRoot.forceActiveFocus()
                    }
                    Keys.onReturnPressed: keyRoot.forceActiveFocus()
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchField.text.length === 0
                        text: "Search wallpapers"
                        color: Appearance.colors.colSubtext
                        font { family: Appearance.fontFamily; pixelSize: 12 }
                    }
                }

                MouseArea {
                    visible: !searchChip.open
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        win.searchOpen = true
                        searchField.forceActiveFocus()
                    }
                }
            }
        }

        // Skew parallelogram deck positioned in lower third (above chromeRow)
        ListView {
            id: skewList
            visible: win.items.length > 0
            anchors {
                bottom: chromeRow.top
                bottomMargin: Math.round(win.height * 0.04)
                horizontalCenter: parent.horizontalCenter
            }
            width: win.deckWidth
            height: win.cardHeight + 24
            orientation: ListView.Horizontal
            spacing: win.sliceSpacing
            clip: false
            cacheBuffer: win.expandedCardWidth * 4
            model: win.items
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: Math.round((width - win.expandedCardWidth) / 2)
            preferredHighlightEnd: preferredHighlightBegin + win.expandedCardWidth
            highlightMoveDuration: Appearance.animDuration(200)
            highlightFollowsCurrentItem: true
            header: Item { width: Math.max(0, Math.round((skewList.width - win.expandedCardWidth) / 2)); height: 1 }
            footer: Item { width: Math.max(0, Math.round((skewList.width - win.expandedCardWidth) / 2)); height: 1 }
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem
                readonly property bool hovered: cardMouse.containsMouse
                readonly property bool active: modelData.path === Wallpapers.currentWallpaper

                width: current ? win.expandedCardWidth : win.sliceWidth
                height: win.cardHeight
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                z: current ? 100 : (hovered ? 90 : 50 - Math.min(Math.abs(index - skewList.currentIndex), 50))

                Behavior on width {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: Appearance.animDuration(180); easing.type: Easing.OutCubic }
                }

                // Fade slices near deck edges
                readonly property real fadeZone: win.sliceWidth * 1.5
                readonly property real _rawOpacity: {
                    if (current || fadeZone <= 0) return 1.0
                    const center = (x - skewList.contentX) + width * 0.5
                    return Math.min(
                        Math.min(1.0, Math.max(0.0, center / fadeZone)),
                        Math.min(1.0, Math.max(0.0, (skewList.width - center) / fadeZone))
                    )
                }
                opacity: Math.round(_rawOpacity * 20) / 20

                containmentMask: Item {
                    function contains(point: point): bool {
                        const w = card.width
                        const h = card.height
                        const sk = win.skewExtent
                        if (h <= 0 || w <= 0) return false
                        return point.x >= sk * (1.0 - point.y / h) && point.x <= w - sk * (point.y / h)
                            && point.y >= 0 && point.y <= h
                    }
                }

                // Subtle skewed drop shadow behind active card
                Shape {
                    visible: card.current
                    x: 4; y: 10
                    width: card.width; height: card.height
                    z: -1
                    antialiasing: true
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: Qt.rgba(0, 0, 0, 0.36)
                        strokeColor: "transparent"
                        startX: win.skewExtent; startY: 0
                        PathLine { x: card.width; y: 0 }
                        PathLine { x: card.width - win.skewExtent; y: card.height }
                        PathLine { x: 0; y: card.height }
                        PathLine { x: win.skewExtent; y: 0 }
                    }
                }

                Item {
                    id: clipWrap
                    anchors.fill: parent

                    Image {
                        anchors.fill: parent
                        source: "file://" + card.modelData.path
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                        mipmap: true
                        sourceSize.width: win.expandedCardWidth + win.skewExtent
                        sourceSize.height: win.cardHeight
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: Qt.rgba(0, 0, 0, card.current ? 0 : (card.hovered ? 0.12 : 0.42))
                        Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 140 } }
                    }

                    layer.enabled: width > 0 && height > 0
                    layer.smooth: card.current
                    layer.samples: card.current ? 4 : 0
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: ShaderEffectSource {
                            sourceItem: Shape {
                                width: clipWrap.width
                                height: clipWrap.height
                                antialiasing: true
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    fillColor: "white"
                                    strokeColor: "transparent"
                                    startX: win.skewExtent; startY: 0
                                    PathLine { x: card.width; y: 0 }
                                    PathLine { x: card.width - win.skewExtent; y: card.height }
                                    PathLine { x: 0; y: card.height }
                                    PathLine { x: win.skewExtent; y: 0 }
                                }
                            }
                        }
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1.0
                    }
                }

                // Active checkmark badge matching screenshot bottom-right corner
                Rectangle {
                    visible: card.active
                    anchors {
                        bottom: parent.bottom
                        right: parent.right
                        bottomMargin: card.current ? 10 : 8
                        rightMargin: card.current ? (win.skewExtent + 10) : Math.round((parent.width + win.skewExtent - width) / 2)
                    }
                    width: 24; height: 24
                    radius: 6
                    color: Appearance.colors.colSurfaceContainerHigh
                    border.width: 1
                    border.color: Appearance.colors.colPrimary

                    Text {
                        anchors.centerIn: parent
                        text: "check"
                        color: Appearance.colors.colPrimary
                        font { family: "Material Symbols Rounded"; pixelSize: 15 }
                    }
                }

                Shape {
                    anchors.fill: parent
                    antialiasing: true
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: card.current ? Appearance.colors.colPrimary : Qt.rgba(0, 0, 0, 0.55)
                        strokeWidth: card.current ? 2 : 1
                        startX: win.skewExtent; startY: 0
                        PathLine { x: card.width; y: 0 }
                        PathLine { x: card.width - win.skewExtent; y: card.height }
                        PathLine { x: 0; y: card.height }
                        PathLine { x: win.skewExtent; y: 0 }
                    }
                }

                MouseArea {
                    id: cardMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (card.current) {
                            Wallpapers.apply(card.modelData.path)
                            GlobalStates.wallpaperSwitcherOpen = false
                        } else {
                            skewList.currentIndex = card.index
                        }
                    }
                }
            }
        }

        // Empty-folder slanted parallelogram card (prevents blank screen when folder has 0 images)
        Item {
            visible: win.items.length === 0
            anchors {
                bottom: chromeRow.top
                bottomMargin: Math.round(win.height * 0.04)
                horizontalCenter: parent.horizontalCenter
            }
            width: Math.round(win.expandedCardWidth * 0.62)
            height: Math.round(win.cardHeight * 0.55)

            MouseArea { anchors.fill: parent }

            Shape {
                anchors.fill: parent
                antialiasing: true
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: Qt.rgba(Appearance.colors.colLayer1.r, Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, 0.92)
                    strokeColor: Appearance.colors.colPrimary
                    strokeWidth: 1.5
                    startX: win.skewExtent; startY: 0
                    PathLine { x: parent.width; y: 0 }
                    PathLine { x: parent.width - win.skewExtent; y: parent.height }
                    PathLine { x: 0; y: parent.height }
                    PathLine { x: win.skewExtent; y: 0 }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 6
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: win.query.length > 0 ? "search_off" : "hide_image"
                    color: Appearance.colors.colPrimary
                    font { family: "Material Symbols Rounded"; pixelSize: 32 }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: win.query.length > 0 ? "No wallpapers match" : "No wallpapers in " + Wallpapers.folder
                    color: Appearance.colors.colOnLayer1
                    font { family: Appearance.fontFamily; pixelSize: 14; weight: Font.DemiBold }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: win.folderItems.length > 0
                        ? "Pick a subfolder below or add .png/.jpg wallpapers"
                        : "Add images to this folder or click a path chip below"
                    color: Appearance.colors.colSubtext
                    font { family: Appearance.fontFamily; pixelSize: 12 }
                }
            }
        }
    }
}
