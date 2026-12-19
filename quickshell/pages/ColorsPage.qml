import QtQuick
import Quickshell
import "../core"
import "../ui"
import "../core/palettes.js" as Palettes

// Colour scheme picker. Enter applies it to the island and to Hyprland.
Item {
    id: root

    readonly property bool searchable: true

    readonly property var shown: {
        const q = Nav.query.trim().toLowerCase();
        return Palettes.order.filter(n => q === "" || n.includes(q));
    }

    function nav(dir) {
        if (dir === "down") list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1);
        else if (dir === "up") list.currentIndex = Math.max(0, list.currentIndex - 1);
    }

    function accept() {
        const name = shown[list.currentIndex];
        if (name) Actions.applyPalette(name);
    }

    Component.onCompleted: list.currentIndex = Math.max(0, shown.indexOf(State.palette))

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
            readonly property var p: Palettes.all[modelData]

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
                color: row.p.bg

                Rectangle {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    radius: 8
                    color: row.p.accent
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
                    model: row.p.swatches

                    Rectangle {
                        required property string modelData
                        width: 8
                        height: 8
                        radius: 4
                        color: modelData
                    }
                }

                Icon {
                    visible: row.modelData === State.palette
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
