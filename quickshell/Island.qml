import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "core"
import "ui"

// The island: a black pill at the top of the screen that grows into whatever
// page Nav asks for. One window per screen; only the focused screen opens.
//
// Keys while a page is open (the island owns the keyboard):
//   Esc closes, Tab / Shift+Tab steps through the pager pages,
//   arrows or Ctrl+H/J/K/L move, Enter confirms, typing searches.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool open: Nav.page !== ""
            && (Nav.screenName === "" || Nav.screenName === modelData.name)
        property string shown: ""

        readonly property var size: win.open
            ? Nav.pages[Nav.page]
            : { w: Actions.toast !== "" ? 150 : Theme.collapsedW, h: Theme.collapsedH }

        anchors { top: true }
        implicitWidth: 1000
        implicitHeight: 480
        color: "transparent"
        mask: Region { item: card }

        // Reserve a bar-sized strip at the top so tiled windows sit below the
        // island instead of underneath it. Expanded pages stay on top as an
        // overlay without changing the reserved height.
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: Theme.gap + Theme.collapsedH + Theme.gap

        WlrLayershell.namespace: "quietloop-island"
        WlrLayershell.layer: win.open ? WlrLayer.Overlay : WlrLayer.Top
        // Keep layer-shell keyboard focus off. Hyprland cancels an active seat
        // grab when a layer changes to Exclusive keyboard focus, which would
        // immediately clear the focus grab below and close the island. The grab
        // itself focuses the island's surface.
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // Click anywhere outside the island to close it.
        HyprlandFocusGrab {
            windows: [win]
            active: win.open
            onCleared: Nav.close()
        }

        SystemClock { id: clock; precision: SystemClock.Minutes }

        function go(dir) {
            const p = loader.item;
            if (p && p.nav) p.nav(dir);
        }

        function handleKey(event) {
            if (!win.open) return;

            const p = loader.item;
            const ctrl = (event.modifiers & Qt.ControlModifier) !== 0;
            const other = (event.modifiers & (Qt.AltModifier | Qt.MetaModifier)) !== 0;
            event.accepted = true;

            switch (event.key) {
            case Qt.Key_Escape: Nav.close(); return;
            case Qt.Key_Tab: Nav.cycle(1); return;
            case Qt.Key_Backtab: Nav.cycle(-1); return;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (p && p.accept) p.accept();
                return;
            case Qt.Key_Left: go("left"); return;
            case Qt.Key_Right: go("right"); return;
            case Qt.Key_Up: go("up"); return;
            case Qt.Key_Down: go("down"); return;
            case Qt.Key_Backspace:
                if (p && p.searchable) Nav.query = Nav.query.slice(0, -1);
                return;
            }

            if (ctrl) {
                switch (event.key) {
                case Qt.Key_H: go("left"); return;
                case Qt.Key_J: go("down"); return;
                case Qt.Key_K: go("up"); return;
                case Qt.Key_L: go("right"); return;
                case Qt.Key_U: Nav.query = ""; return;
                case Qt.Key_W: Nav.query = Nav.query.replace(/\S*\s*$/, ""); return;
                }
                event.accepted = false;
                return;
            }

            if (other) {
                event.accepted = false;
                return;
            }

            if (p && p.key && p.key(event)) return;

            const code = event.text.length > 0 ? event.text.charCodeAt(0) : 0;
            if (p && p.searchable && code >= 32 && code !== 127) {
                Nav.query += event.text;
                return;
            }

            event.accepted = false;
        }

        // Receives every key while a page is open.
        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => win.handleKey(event)
        }

        Item {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.gap
            width: win.size.w
            height: win.size.h

            Behavior on width { NumberAnimation { duration: Theme.dSize; easing.type: Easing.OutBack; easing.overshoot: 0.55 } }
            Behavior on height { NumberAnimation { duration: Theme.dSize; easing.type: Easing.OutBack; easing.overshoot: 0.55 } }

            // The island has no border: a black surface and a soft shadow, nothing else.
            Rectangle {
                id: body
                anchors.fill: parent
                radius: Math.min(height / 2, Theme.radius)
                color: Theme.bg
                visible: false
            }

            MultiEffect {
                anchors.fill: body
                source: body
                shadowEnabled: true
                shadowColor: "#b0000000"
                shadowBlur: 1.0
                shadowVerticalOffset: 10
                autoPaddingEnabled: true
            }

            // Collapsed: the clock, or a short message such as "Saved".
            Row {
                anchors.centerIn: parent
                spacing: 6
                opacity: win.open ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 120 } }

                Icon {
                    visible: Actions.toast !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    name: "camera"
                    size: 13
                    color: Theme.fg
                }

                Text {
                    text: Actions.toast !== "" ? Actions.toast : Qt.formatDateTime(clock.date, "HH:mm")
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: !win.open
                onClicked: Nav.open("home")
            }

            Loader {
                id: loader
                anchors.fill: parent
                anchors.margins: Theme.pad
                source: win.shown !== "" ? Qt.resolvedUrl("pages/" + Nav.pages[win.shown].file) : ""
            }

            // Fade the old page out, swap, fade the new one in.
            SequentialAnimation {
                id: swap
                NumberAnimation { target: loader; property: "opacity"; to: 0; duration: 80 }
                ScriptAction {
                    script: {
                        win.shown = win.open ? Nav.page : "";
                        keys.forceActiveFocus();
                    }
                }
                NumberAnimation { target: loader; property: "opacity"; to: 1; duration: Theme.dFade }
            }
        }

        onOpenChanged: swap.restart()

        Connections {
            target: Nav
            function onPageChanged() { swap.restart(); }
        }
    }
}
