import QtQuick

Item {
    id: root
    property string selectedPose: ""
    property string filter: ""
    readonly property var filteredPoses: []
    visible: false
    width: 0
    height: 0
}
