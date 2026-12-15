pragma ComponentBehavior: Bound

import QtQuick
import qs.core

Item {
    id: root

    property string text: ""
    property real iconSize: 18
    property real fill: 0
    property color color: Appearance.colors.colOnLayer1
    property int glyphWeight: Font.Normal

    implicitWidth: iconSize
    implicitHeight: iconSize

    Text {
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        text: root.text
        color: root.color
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font {
            family: "Material Symbols Rounded"
            pixelSize: root.iconSize
            weight: root.glyphWeight
            hintingPreference: Font.PreferNoHinting
            variableAxes: ({
                "FILL": Math.max(0, Math.min(1, root.fill)),
                "opsz": 24
            })
        }
    }
}
