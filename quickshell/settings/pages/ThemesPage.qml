pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    id: root
    spacing: 14

    property string filterText: ""
    property string variantFilter: "all" // "all" | "dark" | "light"

    readonly property var themeList: {
        const q = root.filterText.trim().toLowerCase()
        return Object.values(Appearance.themes).filter(t => {
            if (root.variantFilter !== "all" && t.variant !== root.variantFilter) return false
            if (q.length === 0) return true
            return String(t.name ?? "").toLowerCase().includes(q) || String(t.id ?? "").toLowerCase().includes(q)
        })
    }

    SectionCard {
        title: "Color Source"
        icon: "palette"

        SettingSwitch {
            icon: "image"
            label: "Match wallpaper colors"
            description: "Extract dominant accent & surfaces via magick when wallpaper changes"
            checked: Appearance.matchWallpaper
            onToggled: val => ThemeService.setMatchWallpaper(val)
        }
        SettingSwitch {
            icon: "dark_mode"
            label: "Dark mode"
            checked: Appearance.darkMode
            onToggled: val => ThemeService.setDarkMode(val)
        }
        SettingSwitch {
            icon: "sync"
            label: "Sync colors to external apps"
            description: "Write generated themes to foot, GTK, Neovim, Niri, and Fastfetch"
            configKey: "appearance.applyTargets"
            defaultValue: true
            onToggled: () => ThemeService.applyCurrent()
        }
    }

    SectionCard {
        title: "Gogh Presets (" + root.themeList.length + ")"
        icon: "gradient"

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            SettingText {
                icon: "search"
                label: "Filter themes"
                placeholder: "gruvbox, catppuccin, nord, tokyo..."
                textValue: root.filterText
                onCommitted: v => root.filterText = v
            }
        }

        SettingChoice {
            icon: "contrast"
            label: "Variant filter"
            selectedValue: root.variantFilter
            choices: [
                { id: "all", label: "All" },
                { id: "dark", label: "Dark", icon: "dark_mode" },
                { id: "light", label: "Light", icon: "light_mode" }
            ]
            onChosen: v => root.variantFilter = v
        }

        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(2, Math.floor(parent.width / 205))
            columnSpacing: 10
            rowSpacing: 10

            Repeater {
                model: root.themeList
                delegate: Rectangle {
                    id: swatch
                    required property var modelData
                    readonly property bool active: !Appearance.matchWallpaper && Appearance.presetId === modelData.id

                    Layout.fillWidth: true
                    height: 74
                    radius: Appearance.rounding.normal
                    color: modelData.ui.layer0
                    border.width: active ? 2 : 1
                    border.color: active ? Appearance.colors.colPrimary : modelData.ui.border

                    ColumnLayout {
                        anchors { fill: parent; margins: 10 }
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: swatch.modelData.name
                                color: swatch.modelData.ui.onLayer0
                                font.pixelSize: 12
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            MaterialSymbol {
                                visible: swatch.active
                                text: "check_circle"
                                iconSize: 15
                                fill: 1
                                color: swatch.modelData.ui.primary
                            }
                        }

                        Row {
                            spacing: 6
                            Repeater {
                                model: [
                                    swatch.modelData.ui.primary,
                                    swatch.modelData.ui.secondary,
                                    swatch.modelData.terminal.palette[2],
                                    swatch.modelData.terminal.palette[3],
                                    swatch.modelData.terminal.palette[4]
                                ]
                                delegate: Rectangle {
                                    required property string modelData
                                    width: 13
                                    height: 13
                                    radius: 7
                                    color: modelData
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ThemeService.setPreset(swatch.modelData.id)
                    }
                }
            }
        }
    }

    SectionCard {
        title: "Styles & Typography"
        icon: "format_paint"

        SettingChoice {
            icon: "style"
            label: "Surface Style"
            configKey: "appearance.style"
            defaultValue: "material"
            choices: [
                { id: "material", label: "Material" },
                { id: "editorial", label: "Editorial" },
                { id: "aurora", label: "Aurora" },
                { id: "liquid", label: "Liquid" },
                { id: "angel", label: "Angel" },
                { id: "regalia", label: "Regalia" }
            ]
        }

        SettingChoice {
            icon: "font_download"
            label: "UI Font Family"
            configKey: "appearance.fontFamily"
            defaultValue: "Google Sans Flex"
            choices: ["Google Sans Flex", "Inter", "Rubik", "Montserrat"]
        }

        SettingSlider {
            icon: "zoom_in"
            label: "UI Scale"
            configKey: "appearance.uiScale"
            from: 0.8
            to: 1.4
            stepSize: 0.05
            unit: "x"
            defaultValue: 1.0
        }

        SettingSlider {
            icon: "rounded_corner"
            label: "Corner Rounding Scale"
            configKey: "appearance.roundingScale"
            from: 0
            to: 1.5
            stepSize: 0.1
            unit: "x"
            defaultValue: 1.0
        }
    }
}
