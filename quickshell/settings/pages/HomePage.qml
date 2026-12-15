pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services
import qs.settings.ui

// Matches iNiR SettingsHome: wallpaper + Mode/Color segmented hero, then 4-up Every Day morphing tiles.
ColumnLayout {
    id: root
    spacing: 24

    readonly property int outer: Math.round(28 * Appearance.roundingScale)
    readonly property int inner: Math.max(2, Math.round(4 * Appearance.roundingScale))
    readonly property bool wide: root.width >= 640
    property bool dndActive: Notifications.silent

    // ── Wallpaper | Mode & Color Hero ──
    GridLayout {
        Layout.fillWidth: true
        columns: root.wide ? 2 : 1
        columnSpacing: 2
        rowSpacing: 2

        // Left: Wallpaper card
        Rectangle {
            id: wallTile
            Layout.fillWidth: !root.wide
            Layout.preferredWidth: root.wide ? Math.round(root.width * 0.45) : -1
            Layout.fillHeight: root.wide
            Layout.preferredHeight: root.wide ? -1 : Math.round(root.width * 9 / 16)
            Layout.minimumHeight: 210
            clip: true
            color: Appearance.colors.colSurfaceContainerHigh
            topLeftRadius: root.outer
            bottomLeftRadius: root.wide ? root.outer : root.inner
            topRightRadius: root.wide ? root.inner : root.outer
            bottomRightRadius: root.inner

            Image {
                anchors.fill: parent
                visible: Wallpapers.currentWallpaper.length > 0 && !/\.(mp4|webm)$/i.test(Wallpapers.currentWallpaper)
                source: visible ? ("file://" + Wallpapers.currentWallpaper) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: Wallpapers.currentWallpaper.length === 0
                text: "No wallpaper active"
                font.family: Appearance.fontFamily
                font.pixelSize: 13
                color: Appearance.colors.colOnSurfaceVariant
            }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 88
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.58) }
                }
            }

            RowLayout {
                anchors { left: parent.left; bottom: parent.bottom; margins: 14 }
                spacing: 6

                Rectangle {
                    height: 36
                    implicitWidth: chgRow.implicitWidth + 28
                    radius: 18
                    color: chgMouse.containsMouse
                        ? Appearance._mix(Appearance.colors.colOnPrimaryContainer, Appearance.colors.colPrimaryContainer, 0.08)
                        : Appearance.colors.colPrimaryContainer

                    RowLayout {
                        id: chgRow
                        anchors.centerIn: parent
                        spacing: 8
                        MaterialSymbol {
                            text: "wallpaper"
                            iconSize: 20
                            color: Appearance.colors.colOnPrimaryContainer
                        }
                        Text {
                            visible: wallTile.width >= 260
                            text: "Change wallpaper"
                            font.family: Appearance.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: Appearance.colors.colOnPrimaryContainer
                        }
                    }

                    MouseArea {
                        id: chgMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["entropy", "ipc", "wallpaperSwitcher", "toggle"])
                    }
                }

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: shufMouse.containsMouse
                        ? Appearance.colors.colSurfaceBright
                        : Qt.rgba(Appearance.colors.colSurfaceContainerHighest.r, Appearance.colors.colSurfaceContainerHighest.g, Appearance.colors.colSurfaceContainerHighest.b, 0.88)
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "shuffle"
                        iconSize: 20
                        color: Appearance.colors.colOnSurface
                    }
                    MouseArea {
                        id: shufMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["entropy", "ipc", "wallpaper", "random"])
                    }
                }
            }
        }

        // Right: Mode + Color stacked HeroTiles
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            // Mode tile
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: modeCol.implicitHeight + 28
                color: Appearance.colors.colSurfaceContainerHigh
                topLeftRadius: root.inner
                topRightRadius: root.wide ? root.outer : root.inner
                bottomLeftRadius: root.inner
                bottomRightRadius: root.inner

                ColumnLayout {
                    id: modeCol
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; leftMargin: 18; rightMargin: 18 }
                    spacing: 8

                    Text {
                        text: "Mode"
                        font.family: Appearance.fontFamily
                        font.pixelSize: 13
                        color: Appearance.colors.colOnSurface
                    }

                    SettingChoice {
                        embedded: true
                        selectedValue: Appearance.darkMode ? "dark" : "light"
                        choices: [
                            { id: "light", label: "Light", icon: "light_mode" },
                            { id: "dark", label: "Dark", icon: "dark_mode" }
                        ]
                        onChosen: v => ThemeService.setDarkMode(v === "dark")
                    }
                }
            }

            // Color tile
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: colorCol.implicitHeight + 28
                color: Appearance.colors.colSurfaceContainerHigh
                topLeftRadius: root.inner
                topRightRadius: root.inner
                bottomLeftRadius: root.wide ? root.inner : root.outer
                bottomRightRadius: root.outer

                ColumnLayout {
                    id: colorCol
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; leftMargin: 18; rightMargin: 18 }
                    spacing: 8

                    Text {
                        text: "Color"
                        font.family: Appearance.fontFamily
                        font.pixelSize: 13
                        color: Appearance.colors.colOnSurface
                    }

                    Text {
                        Layout.topMargin: -6
                        text: Appearance.matchWallpaper
                            ? "Made from your wallpaper"
                            : "Preset: " + (Appearance.activeTheme?.name ?? Appearance.presetId)
                        font.family: Appearance.fontFamily
                        font.pixelSize: 12
                        color: Appearance.colors.colOnSurfaceVariant
                    }

                    // 5-role palette strip
                    Rectangle {
                        implicitWidth: 5 * 36
                        implicitHeight: 20
                        radius: 10
                        clip: true
                        color: "transparent"
                        border.width: 1
                        border.color: Appearance.colors.colOutlineVariant

                        Row {
                            anchors.fill: parent
                            Repeater {
                                model: [
                                    Appearance.colors.colPrimary,
                                    Appearance.colors.colSecondary,
                                    Appearance.colors.colTertiary,
                                    Appearance.colors.colPrimaryContainer,
                                    Appearance.colors.colSecondaryContainer
                                ]
                                delegate: Rectangle {
                                    required property color modelData
                                    width: 36
                                    height: 20
                                    color: modelData
                                }
                            }
                        }
                    }

                    SettingChoice {
                        embedded: true
                        selectedValue: Appearance.matchWallpaper ? "auto" : "preset"
                        choices: [
                            { id: "auto", label: "Match wallpaper", icon: "wallpaper" },
                            { id: "preset", label: "Color preset", icon: "palette" }
                        ]
                        onChosen: v => ThemeService.setMatchWallpaper(v === "auto")
                    }
                }
            }
        }
    }

    // ── Every day (4-up morphing M3 Expressive tiles) ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            Layout.leftMargin: 16
            text: "Every day"
            font.family: Appearance.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Appearance.colors.colOnSurface
        }

        GridLayout {
            Layout.fillWidth: true
            columns: root.width >= 760 ? 4 : 2
            columnSpacing: 8
            rowSpacing: 8

            component DayTile: Rectangle {
                id: day
                property string symbol: ""
                property string label: ""
                property string stateText: ""
                property bool on: false
                signal clicked()

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 60
                radius: day.on ? 18 : 30
                color: day.on
                    ? (dayMouse.containsMouse
                        ? Appearance._mix(Appearance.colors.colOnPrimaryContainer, Appearance.colors.colPrimaryContainer, 0.08)
                        : Appearance.colors.colPrimaryContainer)
                    : (dayMouse.containsMouse
                        ? Appearance._mix(Appearance.colors.colOnSurface, Appearance.colors.colSurfaceContainerHigh, 0.08)
                        : Appearance.colors.colSurfaceContainerHigh)

                Behavior on radius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                Behavior on color { enabled: Appearance.animationsEnabled; ColorAnimation { duration: 130 } }

                RowLayout {
                    anchors { fill: parent; leftMargin: 8; rightMargin: 10 }
                    spacing: 12

                    Rectangle {
                        implicitWidth: 44
                        implicitHeight: 44
                        radius: day.on ? 14 : 22
                        color: day.on
                            ? Appearance.colors.colPrimary
                            : (Appearance.darkMode ? Appearance.colors.colSurfaceBright : Appearance.colors.colSurfaceContainerHighest)

                        Behavior on radius { enabled: Appearance.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: day.symbol
                            iconSize: 22
                            fill: day.on ? 1 : 0
                            color: day.on ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSurface
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            Layout.fillWidth: true
                            text: day.label
                            font.family: Appearance.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: day.on ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnSurface
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: day.stateText
                            font.family: Appearance.fontFamily
                            font.pixelSize: 12
                            color: day.on ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnSurfaceVariant
                            opacity: day.on ? 0.85 : 1
                            elide: Text.ElideRight
                        }
                    }
                }

                MouseArea {
                    id: dayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: day.clicked()
                }
            }

            DayTile {
                symbol: "do_not_disturb_on"
                label: "Do not disturb"
                on: root.dndActive
                stateText: on ? "Popups are quiet" : "Off"
                onClicked: {
                    root.dndActive = !root.dndActive
                    Quickshell.execDetached(["entropy", "ipc", "notifications", "toggleDnd"])
                }
            }

            DayTile {
                symbol: "coffee"
                label: "Keep awake"
                on: Config.options?.services?.idle?.caffeine ?? false
                stateText: on ? "Screen stays on" : "Off"
                onClicked: Config.setValue("services.idle.caffeine", !(Config.options?.services?.idle?.caffeine ?? false))
            }

            DayTile {
                symbol: "lock"
                label: "Lock on sleep"
                on: Config.options?.system?.security?.lockBeforeSleep ?? true
                stateText: on ? "Lock before suspend" : "Off"
                onClicked: Config.setValue("system.security.lockBeforeSleep", !(Config.options?.system?.security?.lockBeforeSleep ?? true))
            }

            DayTile {
                symbol: "blur_on"
                label: "Shell blur"
                on: Config.options?.appearance?.blur ?? true
                stateText: on ? "Compositor blur on" : "Off"
                onClicked: Config.setValue("appearance.blur", !(Config.options?.appearance?.blur ?? true))
            }
        }
    }

    // ── Quick Bar & Surfaces ──
    SectionCard {
        title: "Surfaces"

        SettingChoice {
            icon: "toolbar"
            label: "Active bar style"
            configKey: "bar.style"
            defaultValue: "classic"
            choices: [
                { id: "classic", label: "Classic", icon: "toolbar" },
                { id: "island", label: "Island", icon: "linear_scale" },
                { id: "iris", label: "Notch (iRiS)", icon: "visibility" },
                { id: "pill", label: "Pill", icon: "pill" }
            ]
        }

        SettingSwitch {
            icon: "animation"
            label: "Shell animations"
            description: "Smooth spring & easing transitions across surfaces"
            configKey: "appearance.animations"
            defaultValue: true
        }
    }
}
