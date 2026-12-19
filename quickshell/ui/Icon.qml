import QtQuick
import QtQuick.Effects
import "../core"

// A white SVG from ../icons, painted in any colour.
Item {
    id: root

    property string name: ""
    property color color: Theme.fg
    property int size: 20

    implicitWidth: size
    implicitHeight: size

    Image {
        id: img
        anchors.fill: parent
        source: Qt.resolvedUrl("../icons/" + root.name + ".svg")
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        smooth: true
        visible: false
    }

    MultiEffect {
        anchors.fill: img
        source: img
        colorization: 1.0
        colorizationColor: root.color
    }
}
