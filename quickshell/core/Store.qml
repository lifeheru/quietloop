pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What survives a restart: the chosen palette and wallpaper, plus the paths
// everything else agrees on.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/quietloop"
    readonly property string wallpaperDir: home + "/Pictures/wallpapers"
    readonly property string screenshotDir: home + "/Pictures/Screenshots"

    property alias palette: adapter.palette
    property alias wallpaper: adapter.wallpaper

    function save() { file.writeAdapter(); }

    FileView {
        id: file
        path: root.stateDir + "/state.json"
        atomicWrites: true
        printErrors: false
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) file.writeAdapter();
        }

        adapter: JsonAdapter {
            id: adapter
            property string palette: "anime"
            property string wallpaper: ""
        }
    }
}
