import QtQuick
import Quickshell
import "../core"
import "../ui"
import Quickshell.Io

// Colour scheme picker. Enter applies it to the island and every app via the
// quietloop-theme script (which re-renders templates, swaps the active theme
// and refreshes running apps). The list comes from the generated catalog
// ~/.config/quietloop/current/themes.json and updates live when a theme is
// added or removed.
Item {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")

    readonly property string catalogFile: configHome + "/quietloop/current/themes.json"

    FileView {
        id: catalogView
        path: root.catalogFile
        watchChanges: true
        printErrors: false
        onFileChanged: root.reloadCatalog()
    }

    property var order: []
    property var all: {}

    function reloadCatalog() {
        root.order = []
        root.all = {}
        if (!catalogView.loaded || !catalogView.text()) return
        var list
        try { list = JSON.parse(catalogView.text()) } catch (e) { return }
        for (var i = 0; i < list.length; ++i) {
            var t = list[i]
            root.order.push(t.id)
            root.all[t.id] = t
        }
    }
    Component.onCompleted: root.reloadCatalog()

    readonly property bool searchable: true

    readonly property var shown: {
        const q = Nav.query.trim().toLowerCase();
        return root.order.filter(n => q === "" || n.includes(q));
    }

    function nav(dir) {
        if (dir === "down") list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1);
        else if (dir === "up") list.currentIndex = Math.max(0, list.currentIndex - 1);
    }

    function accept() {
        const name = shown[list.currentIndex];
        if (name) Actions.applyPalette(name);
    }

    Component.onCompleted: {
        list.currentIndex = Math.max(0, shown.indexOf(Store.palette))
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
        placeholder: "Search themes…"
        trailing: root.shown.length > 0 ? (list.currentIndex + 1) + "/" + root.shown.length : ""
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
        boundsBehavior: Flickable.StopAtBounds
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

        model: ScriptModel { values: root.shown }

        delegate: Item {
            id: row
            required property string modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem
            readonly property var t: root.all[modelData]

            width: list.width
            height: 54

            Rectangle {
                anchors.fill: parent
                radius: 14
                color: row.current ? Theme.tileHi : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.dHover } }
            }

            Rectangle {
                id: dot
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                radius: 10
                color: row.t ? row.t.bg : Theme.bg

                Rectangle {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    radius: 8
                    color: row.t ? row.t.accent : Theme.accent
                }
            }

            Text {
                anchors.left: dot.right
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                Repeater {
                    model: row.t ? row.t.swatches : Theme.accentFg ? [Theme.accentFg] : []

                    Rectangle {
                        required property string modelData
                        width: 8
                        height: 8
                        radius: 4
                        color: modelData
                    }
                }

                Icon {
                    visible: row.modelData === Store.palette
                    name: "check"
                    size: 14
                    color: Theme.accent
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
