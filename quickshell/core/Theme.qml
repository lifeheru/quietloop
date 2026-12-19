pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours and layout for the whole shell, read from the active generated theme
// (~/.config/quietloop/current/theme/theme.json). The quietloop-theme script
// rewrites that file whenever the global scheme changes, and watchChanges keeps
// the island colours in sync live — no shell restart required.

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")

    readonly property string themeFile: configHome + "/quietloop/current/theme/theme.json"

    FileView {
        id: themeFileView
        path: root.themeFile
        watchChanges: true
        printErrors: false
        onFileChanged: root._refresh()
    }

    property var _theme: {}
    function _refresh() {
        var t = {}
        if (themeFileView.loaded && themeFileView.text()) {
            try { t = JSON.parse(themeFileView.text()) } catch (e) {}
        }
        root._theme = t
    }
    Component.onCompleted: root._refresh()

    // ── Colours (from the active theme) ───────────────────────────────────
    // These are plain (bindable) properties so switching themes updates the
    // whole island live via watchChanges above.
    property string bgHex: root._theme.bg || "#000000"
    property string fgHex: root._theme.fg || "#ffffff"
    property string mutedHex: root._theme.muted || "#888888"
    property string accentHex: root._theme.accent || "#86a4f5"
    property string accentFgHex: root._theme.accentFg || "#000000"

    property color bg: Qt.color(bgHex)
    property color fg: Qt.color(fgHex)
    property color muted: Qt.color(mutedHex)
    property color accent: Qt.color(accentHex)
    property color accentFg: Qt.color(accentFgHex)
    property color selectionBg: Qt.color(root._theme.accent || "#86a4f5")
    property color selectionFg: Qt.color(root._theme.accentFg || "#000000")
    property color accentDim: Qt.rgba(accent.r, accent.g, accent.b, 0.35)

    property color tile: mix(bg, fg, 0.07)      // buttons, icon tiles
    property color tileHi: mix(bg, fg, 0.12)    // selected row, hover
    property color line: Qt.rgba(fg.r, fg.g, fg.b, 0.10)
    property color danger: "#ff7389"

    // light / dark (used by opencode mode, gtk color-scheme hints)
    property bool light: root._theme.light === true
    property string mode: root.light ? "light" : "dark"

    // ── Shape ─────────────────────────────────────────────────────────────
    readonly property int radius: 30        // expanded island
    readonly property int pad: 18           // inner padding of every page
    readonly property int gap: 10           // distance from the top of the screen
    readonly property int collapsedW: 92
    readonly property int collapsedH: 26

    // ── Type ──────────────────────────────────────────────────────────────
    readonly property string font: "Inter"  // package: inter-font

    // ── Motion ────────────────────────────────────────────────────────────
    readonly property int dSize: 380        // island grows / shrinks
    readonly property int dFade: 160        // content fades
    readonly property int dHover: 120

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    function hex2(v) {
        const s = Math.round(v * 255).toString(16);
        return s.length < 2 ? "0" + s : s;
    }

    function rgb(c) { return hex2(c.r) + hex2(c.g) + hex2(c.b); }
}
