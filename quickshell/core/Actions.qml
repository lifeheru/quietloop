pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Things the island does to the system: power, screenshots, colour scheme.
Singleton {
    id: root

    signal lockRequested()

    property string toast: ""       // short message shown in the collapsed pill

    // ── Power ───────────────────────────────────────────────────────────────
    function lock() { lockRequested(); }

    function sleep() {
        lockRequested();            // lock first, then suspend
        suspendTimer.start();
    }

    function logout() {
        Quickshell.execDetached(["sh", "-c",
            "command -v hyprshutdown >/dev/null 2>&1 && exec hyprshutdown || exec hyprctl dispatch 'hl.dsp.exit()'"]);
    }

    function reboot() { Quickshell.execDetached(["systemctl", "reboot"]); }
    function shutdown() { Quickshell.execDetached(["systemctl", "poweroff"]); }

    Timer {
        id: suspendTimer
        interval: 700
        onTriggered: Quickshell.execDetached(["systemctl", "suspend"])
    }

    // ── Screenshots (hyprshot) ──────────────────────────────────────────────
    property var captureCommand: []

    function capture(mode, clipboardOnly) {
        const cmd = ["hyprshot", "--silent"];
        if (mode === "area") cmd.push("--freeze", "-m", "region");
        else if (mode === "window") cmd.push("-m", "window");
        else cmd.push("-m", "output", "-m", "active");

        if (clipboardOnly) cmd.push("--clipboard-only");
        else cmd.push("-o", State.screenshotDir);

        captureCommand = cmd;
        captureTimer.start();       // give the island time to get out of the picture
    }

    Timer {
        id: captureTimer
        interval: 320
        onTriggered: {
            shot.command = root.captureCommand;
            shot.running = true;
        }
    }

    Process {
        id: shot
        onExited: exitCode => {
            if (exitCode === 0) root.flash("Saved");
        }
    }

    function flash(text) {
        toast = text;
        toastTimer.restart();
    }

    Timer {
        id: toastTimer
        interval: 1800
        onTriggered: root.toast = ""
    }

    // ── Colour scheme ───────────────────────────────────────────────────────
    // Island colours follow State.palette by themselves; Hyprland needs its
    // colour file rewritten and a reload.
    function applyPalette(name) {
        State.palette = name;
        State.save();
        hyprColors.setText(Theme.hyprLua());
    }

    FileView {
        id: hyprColors
        path: State.configHome + "/hypr/quietloop-colors.lua"
        atomicWrites: true
        printErrors: false
        onSaved: Quickshell.execDetached(["hyprctl", "reload"])
    }
}
