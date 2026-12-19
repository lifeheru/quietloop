-- appearance.lua  -  gaps, borders, rounding, shadow and the dwindle layout.
-- Colours: the island's palette picker (Super + Shift + W) rewrites
-- ~/.config/hypr/quietloop-colors.lua and reloads Hyprland. Defaults below
-- are used if that file is missing.

local colors = {
    active_border   = "rgba(86a4f566)",
    inactive_border = "rgba(1f1f1fff)",
    shadow          = "0x66000000",
}

local base = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")
local theme_colors = base .. "/quietloop/current/theme/hypr-colors.lua"
local generated
local ok = false
local theme_ok, theme_generated = pcall(dofile, theme_colors)
if theme_ok and type(theme_generated) == "table" then
    ok, generated = true, theme_generated
else
    ok, generated = pcall(dofile, base .. "/hypr/quietloop-colors.lua")
end
if ok and type(generated) == "table" then
    for key, value in pairs(generated) do colors[key] = value end
end

hl.config({
    general = {
        gaps_in  = 8,       -- between windows
        gaps_out = 16,      -- between windows and the screen edge

        border_size = 1,
        col = {
            active_border   = colors.active_border,
            inactive_border = colors.inactive_border,
        },

        resize_on_border = true,    -- drag a window edge to resize it
        allow_tearing    = true,    -- only for windows marked "immediate" (games)
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 14,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 30,
            render_power = 4,
            color        = colors.shadow,
        },

        blur = { enabled = false },
    },

    dwindle = {
        preserve_split = true,      -- keep the split direction when windows close
    },
})
