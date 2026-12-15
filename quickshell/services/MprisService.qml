pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris as QS

Singleton {
    id: root

    readonly property var players: QS.Mpris.players.values
    readonly property QS.MprisPlayer activePlayer: {
        const list = root.players ?? []
        return list.find(p => p.playbackState === QS.MprisPlaybackState.Playing) ?? list[0] ?? null
    }
    readonly property bool playing: activePlayer?.playbackState === QS.MprisPlaybackState.Playing
    readonly property string title: activePlayer?.trackTitle ?? ""
    readonly property string artist: activePlayer?.trackArtist ?? ""

    function togglePlaying(): void {
        if (activePlayer?.canTogglePlaying) activePlayer.togglePlaying()
    }

    function next(): void {
        if (activePlayer?.canGoNext) activePlayer.next()
    }

    function previous(): void {
        if (activePlayer?.canGoPrevious) activePlayer.previous()
    }
}
