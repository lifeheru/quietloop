import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import "../core"
import "../ui"

// Wallpaper carousel over ~/Pictures/wallpapers. Type to filter by name,
// Ctrl+H / Ctrl+L (or left / right) to move, Enter to apply.
Item {
    id: root

    readonly property bool searchable: true

    property var files: []
    readonly property var shown: {
        const q = Nav.query.trim().toLowerCase();
        return q === "" ? files : files.filter(f => f.name.toLowerCase().includes(q));
    }

    readonly property int itemW: 224
    readonly property int itemH: 140

    function rebuild() {
        const out = [];
        for (let i = 0; i < folder.count; i++) {
            out.push({
                name: folder.get(i, "fileName"),
                path: folder.get(i, "filePath"),
                url: folder.get(i, "fileUrl").toString()
            });
        }
        files = out;
        const at = out.findIndex(f => f.path === State.wallpaper);
        list.currentIndex = at >= 0 ? at : 0;
    }

    function nav(dir) {
        if (dir === "left") list.currentIndex = Math.max(0, list.currentIndex - 1);
        else if (dir === "right") list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1);
    }

    function accept() {
        const f = shown[list.currentIndex];
        if (!f) return;
        State.wallpaper = f.path;
        State.save();
    }

    Connections {
        target: Nav
        function onQueryChanged() { list.currentIndex = 0; }
    }

    FolderListModel {
        id: folder
        folder: "file://" + State.wallpaperDir
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: if (status === FolderListModel.Ready) root.rebuild()
    }

    SearchBar {
        id: search
        anchors.left: parent.left
        anchors.right: parent.right
        text: Nav.query
        placeholder: "Search wallpapers…"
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

    Text {
        anchors.centerIn: list
        visible: root.shown.length === 0
        text: root.files.length === 0 ? "Put images in ~/Pictures/wallpapers" : "No match"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 14
    }

    ListView {
        id: list
        anchors.top: divider.bottom
        anchors.topMargin: 12
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.itemH + 8
        orientation: ListView.Horizontal
        spacing: 14
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: (width - root.itemW) / 2
        preferredHighlightEnd: (width + root.itemW) / 2
        highlightMoveDuration: 300
        currentIndex: 0

        model: ScriptModel { values: root.shown }

        delegate: Item {
            id: card
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem

            width: root.itemW
            height: list.height

            ClippingRectangle {
                anchors.centerIn: parent
                width: root.itemW
                height: root.itemH
                radius: 18
                color: Theme.tile
                scale: card.current ? 1.0 : 0.8
                opacity: card.current ? 1.0 : 0.5

                Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 220 } }

                Image {
                    anchors.fill: parent
                    source: card.modelData.url
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(448, 280)
                    asynchronous: true
                }

                Rectangle {
                    visible: card.modelData.path === State.wallpaper
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 10
                    width: 10
                    height: 10
                    radius: 5
                    color: Theme.accent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (card.current) root.accept();
                        else list.currentIndex = card.index;
                    }
                }
            }
        }
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 18

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.shown[list.currentIndex] ? root.shown[list.currentIndex].name : ""
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.shown.length > 0
            text: (list.currentIndex + 1) + "/" + root.shown.length
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
        }
    }
}
