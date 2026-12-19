import QtQuick
import "../core"

// Page dots: the current one stretches into a pill.
Row {
    id: root

    property int count: 5
    property int current: 0
    signal picked(int i)

    spacing: 6

    Repeater {
        model: root.count

        Rectangle {
            id: dot
            required property int index

            height: 6
            width: index === root.current ? 22 : 6
            radius: 3
            color: index === root.current ? Theme.accent : Theme.accentDim

            Behavior on width { NumberAnimation { duration: Theme.dSize; easing.type: Easing.OutBack } }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -5
                onClicked: root.picked(dot.index)
            }
        }
    }
}
