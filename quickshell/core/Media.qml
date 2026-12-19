pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player the island shows: the one that is playing, else the first one.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: {
        for (const p of players) {
            if (p.isPlaying) return p;
        }
        return players.length > 0 ? players[0] : null;
    }
}
