-- hyprland.lua  -  entry point. Each module is loaded on its own, so a broken
-- file shows a notification instead of taking the whole session down.
local function shelf(name)
    local ok, err = pcall(require, name)
    if ok then return end

    local message = "Hyprland config: " .. name .. " failed: " .. tostring(err)
    print(message)
    local safe = message:gsub("[^%w%s%.:,_/%-]", "")
    pcall(hl.exec_cmd, "notify-send -u critical 'Hyprland config error' '" .. safe .. "'")
end

shelf("conf.env")          -- environment variables (cursor, Qt)
shelf("conf.monitors")     -- screens
shelf("conf.input")        -- keyboard layouts, touchpad, gestures
shelf("conf.appearance")   -- gaps, borders, rounding, shadow, dwindle (colours come from the island)
shelf("conf.animations")   -- how things move
shelf("conf.misc")         -- session-lock recovery, wallpaper
shelf("conf.rules")        -- window and layer rules
shelf("conf.binds.init")   -- apps, windows, workspaces, resize mode
shelf("conf.binds.island") -- everything the island answers to
shelf("conf.binds.media")  -- volume, brightness, playback
shelf("conf.autostart")    -- starts the island (quietloop.service)
