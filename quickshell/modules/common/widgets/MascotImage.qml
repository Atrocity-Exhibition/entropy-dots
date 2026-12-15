import QtQuick

Item {
    id: root
    readonly property bool active: false
    property string pose: ""
    property string requestedPose: ""
    property string surface: ""
    property string fallbackSurface: ""
    property string surfaceOverridePose: ""
    property bool previewMode: false
    visible: false
    width: 0
    height: 0
}
