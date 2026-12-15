pragma Singleton
import QtQuick

// Pruned mascot chaos stub.
QtObject {
    id: root
    readonly property bool enabled: false
    readonly property bool suppressed: true
    readonly property bool allowRearrange: false
    signal hitWidget(string widgetKey, string mode, real vx, real vy)
    signal hitBar(string output, real x, real vx, real vy)
    signal hitDock(string output, real x, real vx, real vy)

    function report(key, x, y, w, h) {}
    function unreport(key) {}
    function rememberOriginal(key, x, y) {}
}
