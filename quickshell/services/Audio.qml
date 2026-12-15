pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    PwObjectTracker {
        objects: [root.sink, root.source].filter(n => n)
    }

    Process {
        id: pwMetaProc
    }

    function setVolume(value: real): void {
        if (!root.sink?.ready || !root.sink.audio) return
        root.sink.audio.muted = false
        root.sink.audio.volume = Math.max(0, Math.min(1.5, value))
    }

    function incrementVolume(step: real): void {
        setVolume(root.volume + (step > 0 ? step : 0.05))
    }

    function decrementVolume(step: real): void {
        setVolume(root.volume - (step > 0 ? step : 0.05))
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
