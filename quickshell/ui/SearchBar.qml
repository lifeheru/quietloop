import QtQuick
import "../core"

// Search line. There is no text field: the island collects the keys itself
// (see Island.qml) and this just shows what was typed.
Item {
    id: root

    property string placeholder: "Search…"
    property string text: ""
    property string trailing: ""

    implicitHeight: 44

    Icon {
        id: glass
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: 18
        color: Theme.muted
    }

    Item {
        anchors.left: glass.right
        anchors.leftMargin: 12
        anchors.right: trail.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        height: 24
        clip: true

        Text {
            id: typed
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            visible: root.text.length > 0
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 15
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 6
            text: root.placeholder
            visible: root.text.length === 0
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 15
        }

        Rectangle {
            id: caret
            anchors.verticalCenter: parent.verticalCenter
            x: typed.visible ? typed.width + 1 : 0
            width: 2
            height: 18
            radius: 1
            color: Theme.accent

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
            }
        }
    }

    Text {
        id: trail
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.trailing
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
    }
}
