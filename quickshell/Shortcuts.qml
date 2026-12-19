import QtQuick
import Quickshell
import Quickshell.Hyprland
import "core"

// Hyprland global shortcuts. hypr/conf/binds/island.lua binds keys to
// "quickshell:<name>"; the names must match. (The lock shortcut lives in Lock.qml.)
Scope {
    // Access the IPC singleton now so focusedMonitor is populated before the
    // first shortcut arrives. GlobalShortcut does not initialize it by itself.
    readonly property var focusedMonitor: Hyprland.focusedMonitor

    GlobalShortcut { name: "launcher";   description: "App launcher";          onPressed: Nav.toggle("launcher") }
    GlobalShortcut { name: "home";       description: "Clock and now playing"; onPressed: Nav.toggle("home") }
    GlobalShortcut { name: "media";      description: "Music";                 onPressed: Nav.toggle("media") }
    GlobalShortcut { name: "calendar";   description: "Calendar";              onPressed: Nav.toggle("calendar") }
    GlobalShortcut { name: "wallpapers"; description: "Wallpapers";            onPressed: Nav.toggle("wallpapers") }
    GlobalShortcut { name: "colors";     description: "Colour scheme";         onPressed: Nav.toggle("colors") }
    GlobalShortcut { name: "capture";    description: "Screenshot";            onPressed: Nav.toggle("capture") }
    GlobalShortcut { name: "power";      description: "Power menu";            onPressed: Nav.toggle("power") }
}
