pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    // Also auto-trigger OSD when volume or mute changes after startup
    property bool _ready: false
    Timer { interval: 800; running: true; onTriggered: root._ready = true }
    Connections {
        target: Audio
        function onVolumeChanged(): void { if (root._ready) GlobalStates.showOsd("volume") }
        function onMutedChanged(): void { if (root._ready) GlobalStates.showOsd("volume") }
        function onMicMutedChanged(): void { if (root._ready) GlobalStates.showOsd("mic") }
    }

    LazyLoader {
        active: GlobalStates.osdOpen

        PanelWindow {
            id: win
            color: "transparent"
            implicitWidth: 280
            implicitHeight: 56

            anchors {
                bottom: true
            }
            margins {
                bottom: 48
            }

            WlrLayershell.namespace: "quickshell:entropy-osd"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            readonly property bool isMic: GlobalStates.osdKind === "mic"
            readonly property bool isBright: GlobalStates.osdKind === "brightness"
            readonly property real level: isMic
                ? (Audio.micMuted ? 0 : Math.min(1, Audio.micVolume))
                : isBright ? GlobalStates.osdBrightness
                : (Audio.muted ? 0 : Math.min(1, Audio.volume))
            readonly property string label: isMic
                ? (Audio.micMuted ? "Mic muted" : "Mic " + Math.round(Audio.micVolume * 100) + "%")
                : isBright ? ("Bright " + Math.round(GlobalStates.osdBrightness * 100) + "%")
                : (Audio.muted ? "Muted" : "Volume " + Math.round(Audio.volume * 100) + "%")

            Rectangle {
                anchors.fill: parent
                radius: Appearance.rounding.full
                color: Appearance.colors.colLayer1
                border.width: 1
                border.color: Appearance.colors.colLayer0Border

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    spacing: 12

                    Text {
                        text: win.label
                        color: Appearance.colors.colOnLayer1
                        font.pixelSize: 13
                        font.bold: true
                        Layout.preferredWidth: 92
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Appearance.colors.colLayer2

                        Rectangle {
                            height: parent.height
                            width: Math.max(0, Math.min(1, win.level)) * parent.width
                            radius: 4
                            color: (win.isMic ? Audio.micMuted : Audio.muted)
                                ? Appearance.colors.colSubtext
                                : Appearance.colors.colPrimary

                            Behavior on width {
                                enabled: Appearance.animationsEnabled
                                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }
            }
        }
    }
}
