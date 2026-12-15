pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.core
import qs.services

Scope {
    id: root

    readonly property string pos: Config.options?.panels?.notificationPosition ?? "topRight"

    LazyLoader {
        active: Notifications.popupList.length > 0

        PanelWindow {
            id: win
            color: "transparent"
            implicitWidth: 360
            implicitHeight: Math.min(600, column.implicitHeight + 16)

            anchors {
                top: root.pos.startsWith("top")
                bottom: root.pos.startsWith("bottom")
                right: root.pos.endsWith("Right")
                left: root.pos.endsWith("Left")
            }
            margins {
                top: 16
                bottom: 16
                right: 16
                left: 16
            }

            WlrLayershell.namespace: "quickshell:entropy-notifications"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            ColumnLayout {
                id: column
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                spacing: 8

                Repeater {
                    model: Notifications.popupList
                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                        Layout.fillWidth: true
                        implicitHeight: cardBody.implicitHeight + 24
                        radius: Appearance.rounding.normal
                        color: Appearance.colors.colLayer1
                        border.width: 1
                        border.color: critical ? Appearance.colors.colSecondary : Appearance.colors.colLayer0Border

                        ColumnLayout {
                            id: cardBody
                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                                margins: 12
                            }
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: card.modelData.appName || "Notification"
                                    color: Appearance.colors.colPrimary
                                    font.pixelSize: 11
                                    font.bold: true
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: "×"
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: 15
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -4
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Notifications.dismiss(card.modelData.id)
                                    }
                                }
                            }

                            Text {
                                visible: (card.modelData.summary ?? "").length > 0
                                text: card.modelData.summary ?? ""
                                color: Appearance.colors.colOnLayer1
                                font.pixelSize: 13
                                font.bold: true
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: (card.modelData.body ?? "").length > 0
                                text: card.modelData.body ?? ""
                                color: Appearance.colors.colSubtext
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                maximumLineCount: 4
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                visible: (card.modelData.actions ?? []).length > 0
                                spacing: 6
                                Repeater {
                                    model: card.modelData.actions ?? []
                                    delegate: Rectangle {
                                        required property var modelData
                                        height: 26
                                        implicitWidth: actText.implicitWidth + 16
                                        radius: Appearance.rounding.small
                                        color: Appearance.colors.colLayer2
                                        Text {
                                            id: actText
                                            anchors.centerIn: parent
                                            text: modelData.text ?? modelData.identifier ?? ""
                                            color: Appearance.colors.colOnLayer1
                                            font.pixelSize: 11
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                modelData.invoke()
                                                Notifications.expirePopup(card.modelData.id)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            onClicked: Notifications.expirePopup(card.modelData.id)
                        }
                    }
                }
            }
        }
    }
}
