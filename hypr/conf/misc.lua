-- misc.lua  -  small switches that belong to the island setup.

hl.config({
    misc = {
        -- The wallpaper is drawn by the island, not by Hyprland.
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,

        -- If the island (which owns the lock screen) crashes while locked, a
        -- restarted island may take the lock over and let you type your password.
        allow_session_lock_restore = true,
    },

    layers = {
        -- The island still shows over a fullscreen window.
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})
