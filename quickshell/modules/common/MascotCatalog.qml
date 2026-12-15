pragma Singleton
import QtQuick

// Pruned mascot subsystem stub: keeps Settings/Background callers safe without shipping mascot assets.
QtObject {
    id: root
    readonly property bool ready: false
    readonly property bool packAvailable: false
    readonly property int revision: 0
    readonly property var collectionPoses: []
    readonly property var desktopWidgetSelectablePoses: []

    function desktopWidgetPosesForGroup(group) { return [] }
    function collectionCategory(pose) { return "" }
    function resolvePose(requestedPose, surface, fallbackSurface) { return "" }
    function sourceFor(pose) { return "" }
    function isAnimated(pose) { return false }
    function scaleFor(pose) { return 1.0 }
    function displayName(pose) { return "" }
    function pickSurfacePose(surface, fallbackSurface, currentPose) { return "" }
}
