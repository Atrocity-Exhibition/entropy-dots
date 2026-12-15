pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core

Scope {
    id: root

    function capture(mode: string): void {
        GlobalStates.regionSelectorOpen = false
        if (mode === "area") {
            Quickshell.execDetached(["sh", "-c", "g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | wl-copy"])
        } else if (mode === "full") {
            Quickshell.execDetached(["sh", "-c", "grim - | wl-copy"])
        } else if (mode === "ocr") {
            Quickshell.execDetached(["sh", "-c", "g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | tesseract stdin stdout 2>/dev/null | wl-copy"])
        } else if (mode === "color") {
            Quickshell.execDetached(["hyprpicker", "-a"])
        }
    }

    LazyLoader {
        active: GlobalStates.regionSelectorOpen

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.namespace: "quickshell:entropy-region"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.22)
                focus: true
                Keys.onEscapePressed: GlobalStates.regionSelectorOpen = false

                MouseArea {
                    anchors.fill: parent
                    onClicked: GlobalStates.regionSelectorOpen = false
                }

                Rectangle {
                    anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: 24 }
                    implicitWidth: barRow.implicitWidth + 24
                    height: 46
                    radius: Appearance.rounding.full
                    color: Appearance.colors.colLayer1
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    RowLayout {
                        id: barRow
                        anchors.centerIn: parent
                        spacing: 8

                        Repeater {
                            model: [
                                { id: "area", label: "Area Snip" },
                                { id: "full", label: "Full Screen" },
                                { id: "ocr", label: "OCR Text" },
                                { id: "color", label: "Color Picker" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                height: 32
                                implicitWidth: txt.implicitWidth + 18
                                radius: Appearance.rounding.full
                                color: mouse.containsMouse ? Appearance.colors.colPrimary : Appearance.colors.colLayer2

                                Text {
                                    id: txt
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: mouse.containsMouse ? Appearance.colors.colLayer0 : Appearance.colors.colOnLayer1
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: mouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.capture(modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
