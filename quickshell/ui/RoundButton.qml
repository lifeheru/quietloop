import QtQuick
import "../core"

// Round icon button. `selected` fills it with the accent.
Rectangle {
    id: root

    property string icon: ""
    property bool selected: false
    property int iconSize: 20
    property int diameter: 44

    signal clicked()
    signal hovered()

    width: diameter
    height: diameter
    radius: diameter / 2
    color: selected ? Theme.accent : Theme.tile

    Behavior on color { ColorAnimation { duration: Theme.dHover } }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.selected ? Theme.accentFg : Theme.fg
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: root.hovered()
        onClicked: root.clicked()
    }
}
