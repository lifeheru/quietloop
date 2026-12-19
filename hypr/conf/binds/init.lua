-- binds/init.lua  -  apps, windows, workspaces, resize mode.
-- Everything here works on a 60% keyboard: no F-row, no numpad, no arrow keys.
-- One modifier family: SUPER acts, SUPER + SHIFT moves or sends.

local M = {}

M.mod = "SUPER"

-- Like hl.bind, but a failing bind is skipped with a message instead of
-- breaking the rest of the config. `make` returns the dispatcher.
function M.safe(keys, make, opts)
    local ok, err = pcall(function() hl.bind(keys, make(), opts) end)
    if not ok then print("bind skipped (" .. keys .. "): " .. tostring(err)) end
end

local mod, safe = M.mod, M.safe

-- Programs. Change them here, nowhere else.
local apps = {
    terminal = "foot",
    browser  = "com.brave.Browser",
    files    = "nemo",
}

-- ─── Apps ───────────────────────────────────────────────────────────────────

hl.bind(mod .. " + Q", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(apps.browser))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(apps.files))

-- ─── Windows: state ─────────────────────────────────────────────────────────

hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + T", hl.dsp.layout("togglesplit"))

safe(mod .. " + F", function()
    return hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })
end)

-- ─── Windows: focus and movement (vim keys) ─────────────────────────────────

local directions = {
    { key = "H", dir = "left"  },
    { key = "J", dir = "down"  },
    { key = "K", dir = "up"    },
    { key = "L", dir = "right" },
}

for _, d in ipairs(directions) do
    hl.bind(mod .. " + " .. d.key, hl.dsp.focus({ direction = d.dir }))
    safe(mod .. " + SHIFT + " .. d.key, function()
        return hl.dsp.window.move({ direction = d.dir })
    end)
end

-- ─── Windows: resize mode ───────────────────────────────────────────────────
-- SUPER + R, then H J K L (hold to repeat). Escape or Return leaves the mode.
-- Stuck? hyprctl dispatch 'hl.dsp.submap("reset")'

hl.bind(mod .. " + R", hl.dsp.submap("resize"))

local ok, err = pcall(hl.define_submap, "resize", function()
    local step = 40
    hl.bind("H", hl.dsp.window.resize({ x = -step, y = 0, relative = true }), { repeating = true })
    hl.bind("L", hl.dsp.window.resize({ x =  step, y = 0, relative = true }), { repeating = true })
    hl.bind("K", hl.dsp.window.resize({ x = 0, y = -step, relative = true }), { repeating = true })
    hl.bind("J", hl.dsp.window.resize({ x = 0, y =  step, relative = true }), { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("return", hl.dsp.submap("reset"))
end)
if not ok then print("resize mode skipped: " .. tostring(err)) end

-- ─── Workspaces ─────────────────────────────────────────────────────────────

for i = 1, 10 do
    local key = i % 10  -- workspace 10 lives on the "0" key
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Jump back to the workspace you were on before
safe(mod .. " + TAB", function()
    return hl.dsp.focus({ workspace = "previous" })
end)

-- Scratchpad: a hidden workspace for a window you want one key away
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- ─── Mouse / touchpad ───────────────────────────────────────────────────────

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
safe(mod .. " + mouse:273", function() return hl.dsp.window.resize() end, { mouse = true })

return M
