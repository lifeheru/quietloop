import QtQuick
import "../core"
import "../ui"

// Screenshot. A = area, W = window, S = screen, C = copy only (no file).
// The picture is copied to the clipboard either way.
Item {
    id: root

    readonly property bool searchable: false

    readonly property var actions: [
        { icon: "scan",       label: "Area",   mode: "area",   key: Qt.Key_A },
        { icon: "app-window", label: "Window", mode: "window", key: Qt.Key_W },
        { icon: "monitor",    label: "Screen", mode: "screen", key: Qt.Key_S }
    ]

    property int current: 0
    property bool clipboardOnly: false

    function run(i) {
        const mode = actions[i].mode;
        const clip = clipboardOnly;
        Nav.close();
        Actions.capture(mode, clip);
    }

    function nav(dir) {
        if (dir === "left") current = Math.max(0, current - 1);
        else if (dir === "right") current = Math.min(actions.length - 1, current + 1);
    }

    function accept() { run(current); }

    function key(event) {
        if (event.key === Qt.Key_C) {
            clipboardOnly = !clipboardOnly;
            return true;
        }
        for (let i = 0; i < actions.length; i++) {
            if (event.key === actions[i].key) {
                current = i;
                return true;
            }
        }
        return false;
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        text: root.clipboardOnly ? "Copy only · press C to save files again" : "Saved to Pictures/Screenshots · press C to copy only"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
    }

    ButtonRow {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        model: root.actions
        current: root.current
        onHoveredAt: i => root.current = i
        onActivated: i => root.run(i)
    }
}
