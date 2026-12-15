//@ pragma UseQApplication
//@ pragma NativeTextRendering
//@ pragma AppId entropy-settings
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.core
import qs.settings

ShellRoot {
    id: root

    readonly property var _config: Config

    SettingsWindow {
        visible: true
        onCloseRequested: Qt.quit()
    }
}
