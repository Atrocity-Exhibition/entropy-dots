pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property list<var> list: []
    readonly property list<var> popupList: list.filter(n => n.popup)
    property bool silent: false
    property int unread: 0

    NotificationServer {
        id: server
        actionsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        bodySupported: true
        imageSupported: true
        keepOnReload: false
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true
            const entry = {
                id: notification.id,
                notification: notification,
                appName: notification.appName ?? "",
                appIcon: notification.appIcon ?? "",
                summary: notification.summary ?? "",
                body: notification.body ?? "",
                image: notification.image ?? "",
                urgency: notification.urgency,
                actions: notification.actions ?? [],
                popup: !root.silent,
                time: Date.now()
            }
            root.list = [entry].concat(root.list)
            root.unread += 1
            if (entry.popup && !(notification.hints?.resident ?? false))
                popupTimeout.createObject(root, { notifId: notification.id })
        }
    }

    Component {
        id: popupTimeout
        Timer {
            required property int notifId
            interval: 5000
            running: true
            repeat: false
            onTriggered: {
                root.expirePopup(notifId)
                destroy()
            }
        }
    }

    function expirePopup(id: int): void {
        root.list = root.list.map(n => n.id === id ? Object.assign({}, n, { popup: false }) : n)
    }

    function dismiss(id: int): void {
        const entry = root.list.find(n => n.id === id)
        if (entry?.notification) entry.notification.dismiss()
        root.list = root.list.filter(n => n.id !== id)
    }

    function dismissAll(): void {
        for (const n of root.list) {
            if (n.notification) n.notification.dismiss()
        }
        root.list = []
        root.unread = 0
    }

    function markRead(): void {
        root.unread = 0
    }
}
