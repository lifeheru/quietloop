import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import "../core"
import "../ui"

// App launcher. Type to filter, Ctrl+J / Ctrl+K (or up / down) to move,
// Enter to start.
Item {
    id: root

    readonly property bool searchable: true

    readonly property var results: {
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        const q = Nav.query.trim().toLowerCase();

        if (q === "")
            return all.slice().sort((a, b) => a.name.localeCompare(b.name));

        const scored = [];
        for (const e of all) {
            const name = e.name.toLowerCase();
            let score = -1;
            if (name.startsWith(q)) score = 0;
            else if (name.includes(" " + q)) score = 1;
            else if (name.includes(q)) score = 2;
            else if ((e.genericName || "").toLowerCase().includes(q)
                  || (e.comment || "").toLowerCase().includes(q)
                  || String(e.keywords || "").toLowerCase().includes(q)) score = 3;
            if (score >= 0) scored.push({ entry: e, score: score });
        }
        scored.sort((a, b) => a.score - b.score || a.entry.name.localeCompare(b.entry.name));
        return scored.map(s => s.entry);
    }

    // Icon lookup: direct icon files outside the theme layout (for example
    // ~/.local/share/icons/ai.opencode.png) are not found by QIcon themes.
    // Scan those directories once, then fall back to Quickshell.iconPath.
    readonly property var iconDirs: {
        const home = Quickshell.env("HOME") || "";
        const dirs = [];
        const dataHome = Quickshell.env("XDG_DATA_HOME") || (home + "/.local/share");
        dirs.push(dataHome + "/icons");
        dirs.push(home + "/.icons");
        const dataDirs = Quickshell.env("XDG_DATA_DIRS") || "/usr/local/share:/usr/share";
        for (const d of dataDirs.split(":")) {
            if (d === "") continue;
            dirs.push(d + "/icons");
            dirs.push(d + "/pixmaps");
        }
        return dirs;
    }

    property var directIcons: ({})

    function addIcons(model, rank) {
        const next = Object.assign({}, root.directIcons);
        let changed = false;
        for (let i = 0; i < model.count; i++) {
            const file = String(model.get(i, "fileName"));
            const dot = file.lastIndexOf(".");
            const key = (dot > 0 ? file.slice(0, dot) : file).toLowerCase();
            if (key === "") continue;
            const old = next[key];
            if (!old || rank < old.rank) {
                next[key] = {
                    url: model.get(i, "fileUrl").toString(),
                    rank: rank
                };
                changed = true;
            }
        }
        if (changed) root.directIcons = next;
    }

    function iconSource(icon) {
        if (!icon) return Quickshell.iconPath("application-x-executable", "application-x-executable");
        if (icon.startsWith("file://") || icon.startsWith("qrc:") || icon.startsWith("image://"))
            return icon;
        if (icon.startsWith("/")) return "file://" + icon;
        const direct = root.directIcons[icon.toLowerCase()];
        if (direct) return direct.url;
        return Quickshell.iconPath(icon, "application-x-executable");
    }

    Item {
        visible: false

        Repeater {
            model: root.iconDirs

            Item {
                id: scan
                required property string modelData
                required property int index

                FolderListModel {
                    id: scanModel
                    folder: "file://" + scan.modelData
                    nameFilters: ["*.png", "*.svg", "*.xpm"]
                    showDirs: false
                    showDotAndDotDot: false
                    caseSensitive: false
                    onStatusChanged: if (status === FolderListModel.Ready) root.addIcons(scanModel, scan.index)
                }
            }
        }
    }

    function nav(dir) {
        if (dir === "down") list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1);
        else if (dir === "up") list.currentIndex = Math.max(0, list.currentIndex - 1);
    }

    function accept() {
        const entry = results[list.currentIndex];
        if (!entry) return;
        Nav.close();
        entry.execute();
    }

    Connections {
        target: Nav
        function onQueryChanged() { list.currentIndex = 0; }
    }

    SearchBar {
        id: search
        anchors.left: parent.left
        anchors.right: parent.right
        text: Nav.query
        placeholder: "Search…"
    }

    Rectangle {
        id: divider
        anchors.top: search.bottom
        anchors.topMargin: 6
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.line
    }

    ListView {
        id: list
        anchors.top: divider.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        clip: true
        spacing: 2
        currentIndex: 0
        boundsBehavior: Flickable.StopAtBounds
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

        model: ScriptModel { values: root.results }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem

            width: list.width
            height: 54

            Rectangle {
                anchors.fill: parent
                radius: 14
                color: row.current ? Theme.tileHi : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.dHover } }
            }

            Rectangle {
                visible: row.current
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 22
                radius: 1.5
                color: Theme.accent
            }

            Rectangle {
                id: tile
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                radius: 10
                color: Theme.tile

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 26
                    source: root.iconSource(row.modelData.icon)
                }
            }

            Column {
                anchors.left: tile.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: row.modelData.name
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: row.modelData.comment || row.modelData.genericName || ""
                    visible: text.length > 0
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: list.currentIndex = row.index
                onClicked: {
                    list.currentIndex = row.index;
                    root.accept();
                }
            }
        }
    }
}
