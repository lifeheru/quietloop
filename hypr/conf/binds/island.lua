-- binds/island.lua  -  the keys the island answers to.
-- Each one is a Hyprland global shortcut ("quickshell:<name>") that the shell
-- registers itself (quickshell/Shortcuts.qml), so a keypress costs no process.
-- Names here and there must match.

local mod = require("conf.binds.init").mod

local function island(keys, name)
    hl.bind(mod .. " + " .. keys, hl.dsp.global("quickshell:" .. name))
end

island("space",          "launcher")    -- apps
island("I",              "home")        -- clock + now playing
island("M",              "media")       -- music
island("semicolon",      "calendar")
island("W",              "wallpapers")
island("SHIFT + W",      "colors")      -- colour scheme
island("P",              "capture")     -- screenshot
island("escape",         "lock")
island("SHIFT + escape", "power")       -- sleep, log out, lock, restart, shut down
