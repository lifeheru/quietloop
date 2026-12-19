import QtQuick
import Quickshell.Io
import "../core"
import "../ui"

// Sleep, log out, lock, restart, shut down.
// Letters pick (S O L R P), left / right move, Enter confirms.
Item {
    id: root

    readonly property bool searchable: false

    readonly property var actions: [
        { icon: "moon",      label: "Sleep",     key: Qt.Key_S },
        { icon: "log-out",   label: "Log out",   key: Qt.Key_O },
        { icon: "lock",      label: "Lock",      key: Qt.Key_L },
        { icon: "rotate-cw", label: "Restart",   key: Qt.Key_R },
        { icon: "power",     label: "Shut down", key: Qt.Key_P }
    ]

    property int current: 2
    property real seconds: 0

    readonly property string uptime: {
        const h = Math.floor(seconds / 3600);
        const m = Math.floor((seconds % 3600) / 60);
        return h > 0 ? "Up " + h + " h " + m + " min" : "Up " + m + " min";
    }

    function run(i) {
        Nav.close();
        switch (i) {
        case 0: Actions.sleep(); break;
        case 1: Actions.logout(); break;
        case 2: Actions.lock(); break;
        case 3: Actions.reboot(); break;
        case 4: Actions.shutdown(); break;
        }
    }

    function nav(dir) {
        if (dir === "left") current = Math.max(0, current - 1);
        else if (dir === "right") current = Math.min(actions.length - 1, current + 1);
    }

    function accept() { run(current); }

    function key(event) {
        for (let i = 0; i < actions.length; i++) {
            if (event.key === actions[i].key) {
                current = i;
                return true;
            }
        }
        return false;
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
        onLoaded: root.seconds = parseFloat(uptimeFile.text().split(" ")[0]) || 0
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        text: root.uptime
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
