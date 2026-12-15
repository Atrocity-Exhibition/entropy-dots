pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

PanelWindow {
    id: win

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "quickshell:entropy-wallpaper-switcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    property string query: ""
    readonly property int skewExtent: 34
    readonly property int cardHeight: 360
    readonly property int sliceWidth: 110
    readonly property int expandedWidth: 520

    readonly property var items: {
        const q = win.query.trim().toLowerCase()
        const out = []
        const m = Wallpapers.model
        for (let i = 0; i < m.count; ++i) {
            const name = String(m.get(i, "fileName") ?? "")
            const path = String(m.get(i, "filePath") ?? "")
            if (!name || !path) continue
            if (q.length > 0 && !name.toLowerCase().includes(q)) continue
            out.push({ name: name, path: path })
        }
        return out
    }

    readonly property string focusedPath: items[skewList.currentIndex]?.path ?? Wallpapers.currentWallpaper

    // Full-screen live wallpaper preview behind the skew deck
    Image {
        anchors.fill: parent
        visible: win.focusedPath.length > 0 && !/\.(mp4|webm)$/i.test(win.focusedPath)
        source: visible ? ("file://" + win.focusedPath) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.55)
        Keys.onEscapePressed: GlobalStates.wallpaperSwitcherOpen = false

        MouseArea {
            anchors.fill: parent
            onClicked: GlobalStates.wallpaperSwitcherOpen = false
        }

        // Top chrome bar: folder, search, count
        Rectangle {
            id: topBar
            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                topMargin: 28
            }
            width: Math.min(parent.width - 80, 620)
            height: 44
            radius: Appearance.rounding.full
            color: Appearance.colors.colLayer1
            border.width: 1
            border.color: Appearance.colors.colLayer0Border

            MouseArea { anchors.fill: parent }

            RowLayout {
                anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                spacing: 12

                Text {
                    text: Wallpapers.folder.split("/").filter(Boolean).pop() || "Wallpapers"
                    color: Appearance.colors.colPrimary
                    font.pixelSize: 13
                    font.bold: true
                }

                Rectangle { width: 1; height: 18; color: Appearance.colors.colLayer0Border }

                Item {
                    Layout.fillWidth: true
                    height: parent.height

                    TextInput {
                        id: searchInput
                        anchors.fill: parent
                        verticalAlignment: TextInput.AlignVCenter
                        color: Appearance.colors.colOnLayer1
                        font.pixelSize: 13
                        focus: GlobalStates.wallpaperSwitcherOpen
                        text: win.query
                        onTextChanged: {
                            win.query = text
                            skewList.currentIndex = 0
                        }
                        Keys.onEscapePressed: GlobalStates.wallpaperSwitcherOpen = false
                        Keys.onLeftPressed: skewList.decrementCurrentIndex()
                        Keys.onRightPressed: skewList.incrementCurrentIndex()
                        onAccepted: {
                            const sel = win.items[skewList.currentIndex]
                            if (sel) {
                                Wallpapers.apply(sel.path)
                                GlobalStates.wallpaperSwitcherOpen = false
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0
                        text: "Filter wallpapers... (←/→, Enter to apply)"
                        color: Appearance.colors.colSubtext
                        font.pixelSize: 12
                    }
                }

                Text {
                    text: win.items.length + " items"
                    color: Appearance.colors.colSubtext
                    font.pixelSize: 12
                }
            }
        }

        // Skew parallelogram slice deck
        ListView {
            id: skewList
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            height: win.cardHeight + 36
            orientation: ListView.Horizontal
            spacing: -14
            clip: false
            model: win.items
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: (width - win.expandedWidth) / 2
            preferredHighlightEnd: (width + win.expandedWidth) / 2
            highlightMoveDuration: Appearance.animationsEnabled ? 220 : 0

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: wheel => {
                    if (wheel.angleDelta.y > 0 || wheel.angleDelta.x > 0) skewList.decrementCurrentIndex()
                    else skewList.incrementCurrentIndex()
                }
            }

            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem

                width: current ? win.expandedWidth : win.sliceWidth
                height: win.cardHeight
                z: current ? 10 : 1

                Behavior on width {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                Item {
                    id: clipWrap
                    anchors.fill: parent

                    Image {
                        anchors.fill: parent
                        visible: !/\.(mp4|webm)$/i.test(card.modelData.path)
                        source: visible ? ("file://" + card.modelData.path) : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: win.expandedWidth
                        sourceSize.height: win.cardHeight
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: /\.(mp4|webm)$/i.test(card.modelData.path)
                        color: Appearance.colors.colLayer2
                        Text {
                            anchors.centerIn: parent
                            text: "VIDEO\n" + card.modelData.name
                            horizontalAlignment: Text.AlignHCenter
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 12
                        }
                    }

                    layer.enabled: true
                    layer.smooth: card.current
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: ShaderEffectSource {
                            sourceItem: Shape {
                                width: clipWrap.width
                                height: clipWrap.height
                                antialiasing: true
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

                // Parallelogram border highlight
                Shape {
                    anchors.fill: parent
                    antialiasing: true
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: card.current ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                        strokeWidth: card.current ? 2.5 : 1
                        startX: win.skewExtent; startY: 0
                        PathLine { x: card.width; y: 0 }
                        PathLine { x: card.width - win.skewExtent; y: card.height }
                        PathLine { x: 0; y: card.height }
                        PathLine { x: win.skewExtent; y: 0 }
                    }
                }

                // Filename pill on centered card
                Rectangle {
                    visible: card.current
                    anchors {
                        bottom: parent.bottom
                        horizontalCenter: parent.horizontalCenter
                        bottomMargin: 14
                    }
                    height: 28
                    width: Math.min(parent.width - win.skewExtent * 2 - 20, nameTxt.implicitWidth + 24)
                    radius: Appearance.rounding.full
                    color: Qt.rgba(0, 0, 0, 0.72)

                    Text {
                        id: nameTxt
                        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: card.modelData.name
                        color: "#ffffff"
                        font.pixelSize: 12
                        elide: Text.ElideMiddle
                    }
                }

                MouseArea {
                    anchors.fill: parent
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
    }
}
