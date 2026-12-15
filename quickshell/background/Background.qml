pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

Scope {
    id: root

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property ShellScreen modelData
            screen: win.modelData
            color: Appearance.colors.colLayer0

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            WlrLayershell.namespace: "quickshell:entropy-background"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            readonly property string wallPath: Wallpapers.currentWallpaper
            readonly property bool hasImage: wallPath.length > 0 && !/\.(mp4|webm)$/i.test(wallPath)

            Image {
                anchors.fill: parent
                visible: win.hasImage
                source: win.hasImage ? ("file://" + win.wallPath) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }
        }
    }
}
