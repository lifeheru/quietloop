import QtQuick
import Quickshell
import "../core"
import "../ui"

// Month view, weeks start on Monday.
// H / L (or left / right) = previous / next month, T = today.
Item {
    id: root

    readonly property bool searchable: false

    SystemClock { id: clock; precision: SystemClock.Hours }

    property int year: new Date().getFullYear()
    property int month: new Date().getMonth()

    readonly property var cells: {
        const lead = (new Date(year, month, 1).getDay() + 6) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(year, month, 1 - lead + i);
            out.push({
                day: d.getDate(),
                inMonth: d.getMonth() === month,
                isToday: d.getFullYear() === clock.date.getFullYear()
                      && d.getMonth() === clock.date.getMonth()
                      && d.getDate() === clock.date.getDate()
            });
        }
        return out;
    }

    function shift(n) {
        let m = month + n;
        let y = year;
        while (m < 0) { m += 12; y--; }
        while (m > 11) { m -= 12; y++; }
        month = m;
        year = y;
    }

    function today() {
        year = clock.date.getFullYear();
        month = clock.date.getMonth();
    }

    function nav(dir) {
        if (dir === "left") shift(-1);
        else if (dir === "right") shift(1);
        else if (dir === "up") shift(-12);
        else if (dir === "down") shift(12);
    }

    function accept() { today(); }

    function key(event) {
        if (event.key === Qt.Key_H) { shift(-1); return true; }
        if (event.key === Qt.Key_L) { shift(1); return true; }
        if (event.key === Qt.Key_T) { today(); return true; }
        return false;
    }

    Item {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        height: 32

        RoundButton {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            diameter: 30
            iconSize: 16
            icon: "chevron-left"
            onClicked: root.shift(-1)
        }

        Text {
            anchors.centerIn: parent
            text: Qt.formatDate(new Date(root.year, root.month, 1), "MMMM yyyy")
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 15
            font.weight: Font.Bold
        }

        RoundButton {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            diameter: 30
            iconSize: 16
            icon: "chevron-right"
            onClicked: root.shift(1)
        }
    }

    Row {
        id: weekdays
        anchors.top: header.bottom
        anchors.topMargin: 12
        anchors.left: parent.left
        anchors.right: parent.right

        Repeater {
            model: ["M", "T", "W", "T", "F", "S", "S"]

            Text {
                required property string modelData
                width: weekdays.width / 7
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }
    }

    Grid {
        anchors.top: weekdays.bottom
        anchors.topMargin: 6
        anchors.left: parent.left
        anchors.right: parent.right
        columns: 7

        Repeater {
            model: root.cells

            Item {
                id: cell
                required property var modelData
                width: parent.width / 7
                height: 36

                Rectangle {
                    anchors.centerIn: parent
                    width: 32
                    height: 32
                    radius: 16
                    color: Theme.accent
                    visible: cell.modelData.isToday
                }

                Text {
                    anchors.centerIn: parent
                    text: cell.modelData.day
                    color: cell.modelData.isToday ? Theme.accentFg
                         : cell.modelData.inMonth ? Theme.fg : Theme.muted
                    opacity: cell.modelData.inMonth || cell.modelData.isToday ? 1.0 : 0.45
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.weight: cell.modelData.isToday ? Font.Bold : Font.Medium
                }
            }
        }
    }
}
