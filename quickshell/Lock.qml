import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pam
import "core"
import "ui"

// The lock screen. Just type: the pill at the top fills with dots, Enter
// unlocks. A wrong password shakes it. Backspace deletes, Esc clears.
//
// Safety: the compositor keeps the screen locked if this process dies. The
// "locked" flag in $XDG_RUNTIME_DIR lets a restarted shell lock again, so you
// can always type your password (needs misc.allow_session_lock_restore).
Scope {
    id: root

    property string typed: ""
    property bool busy: false
    property bool failed: false

    readonly property string flagPath: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/quietloop-locked"

    function lock() {
        if (session.locked) return;
        Nav.close();
        typed = "";
        failed = false;
        busy = false;
        flag.setText("1");
        session.locked = true;
    }

    function unlock() {
        session.locked = false;
        flag.setText("0");
        typed = "";
        failed = false;
        busy = false;
    }

    function submit() {
        if (busy || typed.length === 0) return;
        busy = true;
        failed = false;
        pam.start();
    }

    function press(event) {
        event.accepted = true;
        if (busy) return;

        const ctrl = (event.modifiers & Qt.ControlModifier) !== 0;
        switch (event.key) {
        case Qt.Key_Return:
        case Qt.Key_Enter:
            submit();
            return;
        case Qt.Key_Backspace:
            typed = typed.slice(0, -1);
            failed = false;
            return;
        case Qt.Key_Escape:
            typed = "";
            failed = false;
            return;
        }

        if (ctrl && event.key === Qt.Key_U) {
            typed = "";
            failed = false;
            return;
        }

        const code = event.text.length > 0 ? event.text.charCodeAt(0) : 0;
        if (!ctrl && code >= 32 && code !== 127) {
            typed += event.text;
            failed = false;
            return;
        }

        event.accepted = false;
    }

    GlobalShortcut {
        name: "lock"
        description: "Lock the session"
        onPressed: root.lock()
    }

    Connections {
        target: Actions
        function onLockRequested() { root.lock(); }
    }

    // Survives a crash of this process: see the note at the top.
    FileView {
        id: flag
        path: root.flagPath
        printErrors: false
        onLoaded: if (flag.text().trim() === "1") root.lock()
    }

    PamContext {
        id: pam
        configDirectory: "pam"
        config: "password.conf"

        onPamMessage: {
            if (pam.responseRequired) pam.respond(root.typed);
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.unlock();
            } else {
                root.typed = "";
                root.failed = true;
                root.busy = false;
            }
        }

        onError: error => {
            root.typed = "";
            root.failed = true;
            root.busy = false;
        }
    }

    WlSessionLock {
        id: session

        WlSessionLockSurface {
            color: "black"

            Item {
                id: scene
                anchors.fill: parent
                focus: true
                Keys.onPressed: event => root.press(event)

                SystemClock { id: clock; precision: SystemClock.Minutes }

                Image {
                    anchors.fill: parent
                    source: State.wallpaper !== "" ? "file://" + State.wallpaper : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: scene.width * 1.25
                    asynchronous: true
                }

                Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.26 }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: scene.height * 0.5 - height / 2 + 24
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    color: "#f7f8ff"
                    font.family: Theme.font
                    font.pixelSize: Math.round(scene.height * 0.28)
                    font.weight: Font.Black

                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: "#55000000"
                        shadowBlur: 0.8
                        shadowVerticalOffset: 8
                    }
                }

                // The pill: a lock when idle, dots while typing.
                Rectangle {
                    id: pill
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Theme.gap + 4
                    height: 30
                    width: Math.min(420, Math.max(60, 32 + root.typed.length * 14))
                    radius: height / 2
                    color: "black"

                    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    transform: Translate { id: shake }

                    SequentialAnimation {
                        id: shakeAnim
                        NumberAnimation { target: shake; property: "x"; to: -12; duration: 50 }
                        NumberAnimation { target: shake; property: "x"; to: 12; duration: 70 }
                        NumberAnimation { target: shake; property: "x"; to: -8; duration: 60 }
                        NumberAnimation { target: shake; property: "x"; to: 0; duration: 50 }
                    }

                    Connections {
                        target: root
                        function onFailedChanged() { if (root.failed) shakeAnim.restart(); }
                    }

                    Icon {
                        anchors.centerIn: parent
                        name: "lock"
                        size: 14
                        color: root.failed ? Theme.danger : "#f7f8ff"
                        visible: root.typed.length === 0
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        visible: root.typed.length > 0

                        Repeater {
                            model: root.typed.length

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: "#f7f8ff"
                                opacity: root.busy ? 0.5 : 1
                            }
                        }
                    }
                }
            }
        }
    }
}
