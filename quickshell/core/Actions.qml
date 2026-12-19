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
        else cmd.push("-o", Store.screenshotDir);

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

    // ── Global colour scheme ───────────────────────────────────────────────
    // Picking a scheme in the island runs the quietloop-theme script, which
    // re-renders every app config, swaps the active theme and refreshes the
    // running apps (Hyprland, foot, kitty, mako, GTK, …). The island colours
    // follow live from current/theme/theme.json via Theme.
    function applyPalette(name) {
        Store.palette = name;
        Store.save();
        var script = Store.home + "/.local/bin/quietloop-theme";
        Quickshell.execDetached([script, "set", name]);
    }
}
