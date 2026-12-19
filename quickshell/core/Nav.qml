pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which page the island is showing, on which screen, and the search text.
// "" means collapsed.
Singleton {
    id: root

    property string page: ""
    property string screenName: ""
    property string query: ""

    // Pages you can step through with Tab / Shift+Tab.
    readonly property var pager: ["home", "media", "calendar", "wallpapers", "colors"]

    // Expanded size of every page, and the file that draws it.
    readonly property var pages: ({
        home:       { w: 540, h: 140, file: "HomePage.qml" },
        media:      { w: 540, h: 188, file: "MediaPage.qml" },
        calendar:   { w: 340, h: 320, file: "CalendarPage.qml" },
        launcher:   { w: 520, h: 404, file: "LauncherPage.qml" },
        wallpapers: { w: 880, h: 290, file: "WallpapersPage.qml" },
        colors:     { w: 460, h: 340, file: "ColorsPage.qml" },
        power:      { w: 400, h: 150, file: "PowerPage.qml" },
        capture:    { w: 420, h: 150, file: "CapturePage.qml" }
    })

    function open(name) {
        const focused = Hyprland.focusedMonitor
            || Hyprland.monitors.values.find(m => m.focused);
        const monitor = focused || Quickshell.screens[0];
        screenName = monitor ? monitor.name : "";
        if (name !== page) query = "";
        page = name;
    }

    function close() {
        page = "";
        query = "";
    }

    function toggle(name) {
        if (page === name) close();
        else open(name);
    }

    function cycle(step) {
        const i = pager.indexOf(page);
        if (i < 0) return;
        open(pager[(i + step + pager.length) % pager.length]);
    }
}
