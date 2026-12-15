pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.widgets.clock

Scope {
    id: root

    readonly property bool clockEnabled: Config.options?.widgets?.clock?.enable ?? false

    Variants {
        model: root.clockEnabled ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors { top: true; left: true }
            margins { top: 64; left: 32 }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:entropy-widgets"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            implicitWidth: clock.implicitWidth
            implicitHeight: clock.implicitHeight

            ClockWidget {
                id: clock
                width: clock.implicitWidth
                height: clock.implicitHeight
            }
        }
    }
}
