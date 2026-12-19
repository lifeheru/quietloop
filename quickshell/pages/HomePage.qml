import QtQuick
import Quickshell
import Quickshell.Widgets
import "../core"
import "../ui"

// Clock and date on the left, what is playing on the right.
Item {
    id: root

    readonly property bool searchable: false
    readonly property var player: Media.player

    function nav(dir) {
        if (dir === "right") Nav.cycle(1);
        else if (dir === "left") Nav.cycle(-1);
    }

    function accept() { Nav.open("media"); }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 46
            font.weight: Font.DemiBold
        }

        Text {
            text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 13
        }
    }

    Item {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 230

        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 6
            spacing: 10
            visible: root.player !== null

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: 170
                spacing: 1

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    text: root.player ? (root.player.trackTitle || "Unknown title") : ""
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    text: root.player ? (root.player.trackArtist || root.player.identity) : ""
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 13
                }
            }

            ClippingRectangle {
                width: 36
                height: 36
                radius: 9
                color: Theme.tile

                Image {
                    anchors.fill: parent
                    source: root.player ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(96, 96)
                    asynchronous: true
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.left: parent.left
            y: 56
            height: 1
            color: Theme.line
        }

        Dots {
            anchors.right: parent.right
            y: 72
            count: Nav.pager.length
            current: 0
            onPicked: i => Nav.open(Nav.pager[i])
        }
    }
}
