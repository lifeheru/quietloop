import QtQuick
import Quickshell
import Quickshell.Widgets
import "../core"
import "../ui"

// Now playing, with controls. Left / right = previous / next track,
// Enter or Space = play / pause.
Item {
    id: root

    readonly property bool searchable: false
    readonly property var player: Media.player

    function nav(dir) {
        if (!player) return;
        if (dir === "left" && player.canGoPrevious) player.previous();
        else if (dir === "right" && player.canGoNext) player.next();
    }

    function accept() {
        if (player && player.canTogglePlaying) player.togglePlaying();
    }

    function key(event) {
        if (event.key === Qt.Key_Space) {
            accept();
            return true;
        }
        return false;
    }

    ClippingRectangle {
        id: art
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 128
        height: 128
        radius: 20
        color: Theme.tile

        Image {
            anchors.fill: parent
            source: root.player ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(320, 320)
            asynchronous: true
        }

        Icon {
            anchors.centerIn: parent
            name: "music"
            size: 36
            color: Theme.muted
            visible: !root.player || root.player.trackArtUrl === ""
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 70
        visible: root.player === null
        text: "Nothing playing"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 15
    }

    Column {
        visible: root.player !== null
        anchors.left: art.right
        anchors.leftMargin: 22
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.player ? (root.player.trackTitle || "Unknown title") : ""
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.player ? (root.player.trackArtist || "Unknown artist") : ""
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 15
        }

        Item { width: 1; height: 12 }

        Row {
            spacing: 14

            RoundButton {
                icon: "skip-back"
                iconSize: 18
                diameter: 40
                onClicked: root.nav("left")
            }

            RoundButton {
                icon: root.player && root.player.isPlaying ? "pause" : "play"
                iconSize: 22
                diameter: 48
                selected: true
                onClicked: root.accept()
            }

            RoundButton {
                icon: "skip-forward"
                iconSize: 18
                diameter: 40
                onClicked: root.nav("right")
            }
        }
    }
}
