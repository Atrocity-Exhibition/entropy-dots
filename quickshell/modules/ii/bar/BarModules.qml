pragma Singleton
import QtQuick
import Quickshell
import qs.modules.common
import qs.services

/**
 * The bar's module catalogue and every move of a module, for both layouts.
 *
 * Classic, islands, scenic and frame bars keep five zones in material.bar.layout.<zone>.
 * One owner reads them, names the modules and writes the moves, so the Settings editor and
 * the in-place edit marks cannot drift apart. Writes go through Config.setNestedValues per leaf
 * (never a whole JsonObject).
 *
 * Index contract: move() and add() take the insert slot in the list as it is BEFORE the move,
 * so a caret drawn between two modules maps straight onto it.
 */
Singleton {
    id: root

    readonly property string variant: "classic"
    readonly property bool isM3: false
    // Room an empty module keeps on the bar in edit mode, so it can still be carried.
    readonly property real standInWidth: 80

    // ─── Classic (five zones) ───────────────────────────────────────────
    readonly property var classicZones: ["left", "centerLeft", "center", "centerRight", "right"]
    readonly property var classicDefaults: ({
        left: ["leftSidebarButton", "activeWindow"],
        centerLeft: ["resources", "media"],
        center: ["workspaces"],
        centerRight: ["clock", "utilButtons", "battery"],
        right: ["rightSidebarButton", "tray", "timer", "shellUpdate", "spacer", "weather"],
    })
    readonly property var classicKnownIds: [
        "leftSidebarButton", "activeWindow", "resources", "media", "workspaces",
        "clock", "utilButtons", "battery", "rightSidebarButton", "tray", "timer", "shellUpdate", "spacer", "weather"
    ]
    readonly property bool classicMigrated: Config.options?.material?.bar?.layout?.migrated === true

    function classicIcon(id) {
        if (id === "activeWindow" && (Config.options?.material?.bar?.modules?.taskbar ?? false))
            return "dock_to_bottom"
        return ({ leftSidebarButton: "side_navigation", activeWindow: "window",
            resources: "memory", media: "music_note", workspaces: "workspaces", clock: "schedule",
            utilButtons: "build", battery: "battery_full", rightSidebarButton: "call_to_action",
            tray: "shelf_auto_hide", timer: "timer", shellUpdate: "system_update", spacer: "space_bar",
            weather: "cloud" })[id] || "widgets"
    }
    function classicLabel(id) {
        if (id === "activeWindow" && (Config.options?.material?.bar?.modules?.taskbar ?? false))
            return Translation.tr("Taskbar")
        return ({ leftSidebarButton: Translation.tr("Left sidebar"), activeWindow: Translation.tr("Active window"),
            resources: Translation.tr("Resources"), media: Translation.tr("Media"),
            workspaces: Translation.tr("Workspaces"), clock: Translation.tr("Clock"), utilButtons: Translation.tr("Utility buttons"),
            battery: Translation.tr("Battery"), rightSidebarButton: Translation.tr("Right sidebar"), tray: Translation.tr("System tray"),
            timer: Translation.tr("Timer"), shellUpdate: Translation.tr("Shell update"), spacer: Translation.tr("Flexible spacer"),
            weather: Translation.tr("Weather") })[id] || id
    }
    function classicZoneLabel(z) {
        return ({ left: Translation.tr("Left edge"), centerLeft: Translation.tr("Center left"),
            center: Translation.tr("Center"), centerRight: Translation.tr("Center right"),
            right: Translation.tr("Right edge") })[z] || z
    }
    function classicZoneIcon(z) {
        return ({ left: "first_page", centerLeft: "align_horizontal_left", center: "align_horizontal_center",
            centerRight: "align_horizontal_right", right: "last_page" })[z] || "widgets"
    }
    function classicIds(zone) {
        if (!root.classicMigrated) return Array.from(root.classicDefaults[zone] ?? [])
        const a = Config.options?.material?.bar?.layout?.[zone]
        const ids = (a && a.length >= 0) ? Array.from(a) : Array.from(root.classicDefaults[zone] ?? [])
        const hasActiveWindow = root.classicZones.some(name =>
            (Config.options?.material?.bar?.layout?.[name] ?? []).includes("activeWindow"))
        // A lone legacy "taskbar" id is the activeWindow slot; beside a real one it is a ghost.
        return ids
            .map(id => id === "taskbar" && !hasActiveWindow ? "activeWindow" : id)
            .filter(id => id !== "taskbar")
    }

    // ─── Reading (variant arg kept for caller compat) ───────────────────
    function zones(variant) { return root.classicZones }
    function zoneLabel(zone, variant) { return root.classicZoneLabel(zone) }
    function ids(zone, variant) { return root.classicIds(zone) }
    function catalogueIds(variant) { return root.classicKnownIds }
    function multipleAllowed(id, variant) { return id === "spacer" }
    function info(id, variant) {
        return { name: root.classicLabel(id), icon: root.classicIcon(id), description: "" }
    }
    function placed(variant) {
        let all = []
        const z = root.zones(variant)
        for (let i = 0; i < z.length; i++) all = all.concat(root.ids(z[i], variant))
        return all
    }
    // Catalogue ids that are not on the bar (reusable ones are always offered).
    function available(variant) {
        const on = root.placed(variant)
        return root.catalogueIds(variant).filter(id => root.multipleAllowed(id, variant) || !on.includes(id))
    }

    // ─── Writing ────────────────────────────────────────────────────────
    // next: { zone: ids } for the zones that changed.
    function _commit(next, variant) {
        const u = {}
        if (!root.classicMigrated) {
            for (const z of root.classicZones)
                u["material.bar.layout." + z] = Array.from(root.classicDefaults[z])
            u["material.bar.layout.migrated"] = true
        }
        for (const z of Object.keys(next))
            u["material.bar.layout." + z] = next[z]
        Config.setNestedValues(u)
    }
    function resetClassic() {
        const u = { "material.bar.layout.migrated": true }
        for (const z of root.classicZones)
            u["material.bar.layout." + z] = Array.from(root.classicDefaults[z])
        Config.setNestedValues(u)
    }

    // Replace one zone's list as it is (the Settings list editors hand over whole lists).
    function setIds(zone, list, variant) {
        const next = {}
        next[zone] = Array.from(list ?? [])
        root._commit(next, variant)
    }
    function move(fromZone, fromIndex, toZone, toIndex, variant) {
        const src = root.ids(fromZone, variant)
        if (!root.zones(variant).includes(toZone) || fromIndex < 0 || fromIndex >= src.length)
            return false
        const moved = src.splice(fromIndex, 1)[0]
        const same = fromZone === toZone
        const dst = same ? src : root.ids(toZone, variant)
        let at = toIndex
        if (same && at > fromIndex) at--
        at = Math.max(0, Math.min(at, dst.length))
        if (same && at === fromIndex) return false
        dst.splice(at, 0, moved)
        const next = {}
        next[fromZone] = src
        next[toZone] = dst
        root._commit(next, variant)
        return true
    }
    function remove(zone, index, variant) {
        const list = root.ids(zone, variant)
        if (index < 0 || index >= list.length) return false
        list.splice(index, 1)
        const next = {}
        next[zone] = list
        root._commit(next, variant)
        return true
    }
    function add(id, zone, index, variant) {
        if (!root.zones(variant).includes(zone) || !root.catalogueIds(variant).includes(id)) return false
        if (!root.multipleAllowed(id, variant) && root.placed(variant).includes(id)) return false
        const list = root.ids(zone, variant)
        const at = (index === undefined || index < 0) ? list.length : Math.max(0, Math.min(index, list.length))
        list.splice(at, 0, id)
        const next = {}
        next[zone] = list
        root._commit(next, variant)
        return true
    }

    // Rect of an item in screen coordinates. A layer-shell window does not know where it sits, but a
    // bar is full width on its edge, so the origin follows from the window and the screen.
    function screenRect(item, win, screen, far, vertical) {
        if (!item || !win) return ({ x: 0, y: 0, width: 0, height: 0 })
        const outW = screen?.width > 0 ? screen.width : win.width
        const outH = screen?.height > 0 ? screen.height : win.height
        const originX = vertical ? (far ? outW - win.width : 0) : win.width >= outW - 2 ? 0 : (outW - win.width) / 2
        const originY = vertical ? (win.height >= outH - 2 ? 0 : (outH - win.height) / 2) : far ? outH - win.height : 0
        const p = item.mapToItem(null, 0, 0)
        return { x: originX + p.x, y: originY + p.y, width: item.width, height: item.height }
    }
}
