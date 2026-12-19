pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.iris.frame
import qs.modules.iris.pieces
import qs.modules.iris.state

Singleton {
    id: root

    readonly property var barZonePaths: ["iris.bar.fullStart", "iris.bar.fullCenter", "iris.bar.fullEnd"]
    readonly property var barZoneFactory: [["workspaces", "window"], ["island"], ["tray", "notifications", "sound", "controls"]]

    function normalizeBarZones(value: var): var {
        const seen = []
        const out = [0, 1, 2].map(i => Array.from(value?.[i] ?? []).map(String).filter(id => {
            if (!id.length || id !== "|" && seen.includes(id)) return false
            seen.push(id)
            return true
        }))
        if (!seen.includes("island")) out[1].unshift("island")
        return out
    }

    function configuredBarZones(): var {
        return root.normalizeBarZones(root.barZonePaths.map((path, i) => Config.getNestedValue(path, root.barZoneFactory[i])))
    }

    function barZonesFor(screen: string): var {
        void Config.revision
        const out = root.configuredBarZones()
        const absorbed = IrisState.absorbed?.[screen] ?? ({})
        const enabled = id => IrisFrame.extraOn(Config.options?.iris?.bubbles?.extras, id)
        const start = Array.from(absorbed.islandStart ?? []).filter(enabled)
        const end = Array.from(absorbed.island ?? []).filter(id => !start.includes(id) && enabled(id))
        const carried = IrisPieces.carriedBy(Config.options?.iris?.bubbles, Config.options?.iris?.bar?.pieces ?? []).filter(id => id !== "media")
        const explicit = [].concat(...out)
        out[0] = out[0].concat(start.filter(id => !explicit.includes(id)))
        out[2] = out[2].concat(carried.concat(end).filter(id => !explicit.includes(id)))
        return root.normalizeBarZones(out)
    }

    function setBarZonesFor(next: var, screen: string): void {
        const previous = root.barZonesFor(screen)
        const normalized = root.normalizeBarZones(next)
        if (JSON.stringify(previous) === JSON.stringify(normalized)) return
        const updates = ({})
        root.barZonePaths.forEach((path, i) => updates[path] = normalized[i])
        const kept = [].concat(...normalized).map(id => IrisPieces.barKind(id))
        const removed = [].concat(...previous).map(id => IrisPieces.barKind(id)).filter(id => !kept.includes(id))
        const legacy = Array.from(Config.options?.iris?.bar?.pieces ?? [])
        if (legacy.some(id => removed.includes(id))) updates["iris.bar.pieces"] = legacy.filter(id => !removed.includes(id))
        for (const id of removed)
            if (IrisPieces.extraIds.includes(id) && IrisFrame.extraOn(Config.options?.iris?.bubbles?.extras, id))
                updates["iris.bubbles.extras." + id + ".enable"] = false
        Config.setNestedValues(updates)
    }

    function moveBarPiece(kind: string, zone: int, before: string, screen: string): void {
        if (!kind.length || kind === "|" || zone < -1 || zone > 2 || kind === "island" && zone < 0) return
        const previous = root.barZonesFor(screen)
        const next = previous.map(list => list.filter(id => id !== kind))
        if (zone >= 0) {
            const at = next[zone].indexOf(before)
            next[zone].splice(at < 0 ? next[zone].length : at, 0, kind)
        }
        root.setBarZonesFor(next, screen)
    }
}
