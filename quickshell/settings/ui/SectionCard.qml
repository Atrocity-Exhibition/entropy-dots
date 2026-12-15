pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core

// M3 Expressive section: accent/label subheader above a 2 px-spaced run of segmented tiles.
ColumnLayout {
    id: root

    property string title: ""
    property string icon: ""
    property string description: ""
    default property alias content: bodyCol.data

    Layout.fillWidth: true
    spacing: 8

    function _relayout(): void {
        let run = []
        const flush = () => {
            for (let i = 0; i < run.length; ++i) {
                run[i].tileTop = (i === 0)
                run[i].tileBottom = (i === run.length - 1)
            }
            run = []
        }
        const kids = bodyCol.children
        for (let i = 0; i < kids.length; ++i) {
            const c = kids[i]
            if (!c || !c.visible)
                continue
            if (c.hasOwnProperty("tileTop") && c.hasOwnProperty("tileBottom"))
                run.push(c)
            else if (c.implicitHeight > 0 || c.height > 0)
                flush()
        }
        flush()
    }

    Text {
        visible: root.title.length > 0
        Layout.fillWidth: true
        Layout.leftMargin: 16
        Layout.rightMargin: 16
        text: root.title
        font.family: Appearance.fontFamily
        font.pixelSize: 13
        font.weight: Font.Medium
        color: Appearance.colors.colOnSurface
        wrapMode: Text.WordWrap
    }

    Text {
        visible: root.description.length > 0
        Layout.fillWidth: true
        Layout.leftMargin: 16
        Layout.rightMargin: 16
        Layout.topMargin: -4
        text: root.description
        font.family: Appearance.fontFamily
        font.pixelSize: 12
        color: Appearance.colors.colOnSurfaceVariant
        wrapMode: Text.WordWrap
    }

    ColumnLayout {
        id: bodyCol
        Layout.fillWidth: true
        spacing: 2
        onChildrenChanged: Qt.callLater(root._relayout)
        onImplicitHeightChanged: Qt.callLater(root._relayout)
        Component.onCompleted: Qt.callLater(root._relayout)
    }
}
