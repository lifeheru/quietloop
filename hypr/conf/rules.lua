-- rules.lua  -  per-window and per-layer rules.

-- Ignore "maximize" requests from apps.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- The island and the wallpaper animate themselves; Hyprland's own layer
-- fade would fight with that.
hl.layer_rule({
    name    = "quietloop-no-anim",
    match   = { namespace = "^quietloop-" },
    no_anim = true,
})
