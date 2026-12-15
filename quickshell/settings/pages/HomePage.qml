pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Quick Look"
        icon: "home"
        description: "Mode, wallpaper color sync, and surface presets"

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Rectangle {
                width: 170
                height: 100
                radius: Appearance.rounding.normal
                color: Appearance.colors.colLayer2
                clip: true

                Image {
                    anchors.fill: parent
                    visible: Wallpapers.currentWallpaper.length > 0 && !/\.(mp4|webm)$/i.test(Wallpapers.currentWallpaper)
                    source: visible ? ("file://" + Wallpapers.currentWallpaper) : ""
                    fillMode: Image.PreserveAspectCrop
                }

                Text {
                    anchors.centerIn: parent
                    visible: Wallpapers.currentWallpaper.length === 0
                    text: "No wallpaper"
                    color: Appearance.colors.colSubtext
                    font.pixelSize: 12
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "Theme: " + (Appearance.activeTheme?.name ?? Appearance.presetId)
                    color: Appearance.colors.colOnLayer0
                    font.pixelSize: 14
                    font.bold: true
                }
                Text {
                    text: "Bar: " + (Config.options?.bar?.style ?? "classic") + "  ·  Orbit: " + ((Config.options?.orbit?.enable ?? true) ? "ON" : "OFF")
                    color: Appearance.colors.colSubtext
                    font.pixelSize: 12
                }
                RowLayout {
                    spacing: 8
                    Repeater {
                        model: [
                            Appearance.colors.colPrimary,
                            Appearance.colors.colSecondary,
                            Appearance.colors.colLayer2,
                            Appearance.colors.colOnLayer0
                        ]
                        delegate: Rectangle {
                            required property color modelData
                            width: 18
                            height: 18
                            radius: 9
                            color: modelData
                            border.width: 1
                            border.color: Appearance.colors.colLayer0Border
                        }
                    }
                }
            }
        }

        SettingSwitch {
            icon: "dark_mode"
            label: "Dark mode"
            description: "Switch between dark and light surface palettes"
            checked: Appearance.darkMode
            onToggled: val => ThemeService.setDarkMode(val)
        }
        SettingSwitch {
            icon: "image"
            label: "Match wallpaper colors"
            description: "Derive palette automatically from the active wallpaper"
            checked: Appearance.matchWallpaper
            onToggled: val => ThemeService.setMatchWallpaper(val)
        }
        SettingSwitch {
            icon: "blur_on"
            label: "Compositor & shell blur"
            configKey: "appearance.blur"
            defaultValue: true
        }
        SettingSwitch {
            icon: "animation"
            label: "Shell animations"
            configKey: "appearance.animations"
            defaultValue: true
        }
    }

    SectionCard {
        title: "Quick Bar & Dock"
        icon: "toast"

        SettingChoice {
            icon: "view_quilt"
            label: "Active Bar Style"
            configKey: "bar.style"
            defaultValue: "classic"
            choices: [
                { id: "classic", label: "Classic", icon: "toolbar" },
                { id: "island", label: "Island", icon: "linear_scale" },
                { id: "iris", label: "Notch (iRiS)", icon: "visibility" },
                { id: "pill", label: "Pill (Ricelin)", icon: "pill" }
            ]
        }

        SettingSwitch {
            icon: "call_to_action"
            label: "Enable Dock"
            configKey: "dock.enable"
            defaultValue: true
        }

        SettingAction {
            icon: "wallpaper"
            label: "Skew Wallpaper Switcher"
            description: "Open the parallelogram wallpaper selector"
            buttonText: "Open"
            accent: true
            onActivated: Quickshell.execDetached(["entropy", "ipc", "wallpaperSwitcher", "open"])
        }
    }
}
