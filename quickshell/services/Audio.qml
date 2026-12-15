pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.core

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    readonly property real maxVolume: {
        const pct = Config.options?.system?.audio?.maxVolumePercent ?? 100
        const safe = Config.options?.system?.audio?.earbangProtection ?? true
        return Math.max(0.1, Math.min(safe ? 1.0 : 1.5, pct / 100.0))
    }
    readonly property real defaultStep: Math.max(0.01, (Config.options?.system?.audio?.stepPercent ?? 5) / 100.0)

    PwObjectTracker {
        objects: [root.sink, root.source].filter(n => n)
    }

    Process {
        id: pwMetaProc
    }

    function setVolume(value: real): void {
        if (!root.sink?.ready || !root.sink.audio) return
        root.sink.audio.muted = false
        root.sink.audio.volume = Math.max(0, Math.min(root.maxVolume, value))
    }

    function incrementVolume(step = -1): void {
        setVolume(root.volume + (step > 0 ? step : root.defaultStep))
    }

    function decrementVolume(step = -1): void {
        setVolume(root.volume - (step > 0 ? step : root.defaultStep))
    }

    function toggleMute(): void {
        if (!root.sink?.ready || !root.sink.audio) return
        root.sink.audio.muted = !root.sink.audio.muted
    }

    function toggleMicMute(): void {
        if (!root.source?.ready || !root.source.audio) return
        root.source.audio.muted = !root.source.audio.muted
    }

    function setDefaultSink(node: PwNode): void {
        if (!node) return
        Pipewire.preferredDefaultAudioSink = node
        const name = String(node.properties?.["node.name"] ?? node.name ?? "")
        if (name.length > 0)
            pwMetaProc.exec(["pw-metadata", "-n", "default", "0", "default.audio.sink", JSON.stringify({ name: name })])
    }
}
