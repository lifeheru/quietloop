import QtQuick
import "../core"

// A row of round buttons with the name of the selected one underneath.
// model: [{ icon, label }]
Item {
    id: root

    property var model: []
    property int current: 0
    signal activated(int index)
    signal hoveredAt(int index)

    implicitHeight: 88

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 18

        Repeater {
            model: root.model

            RoundButton {
                required property var modelData
                required property int index

                icon: modelData.icon
                selected: index === root.current
                onHovered: root.hoveredAt(index)
                onClicked: root.activated(index)
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: row.bottom
        anchors.topMargin: 12
        text: root.model[root.current] ? root.model[root.current].label : ""
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }
}
