-- autostart.lua  -  what starts with the session.

hl.on("hyprland.start", function()
    -- The island runs as a systemd user service so it restarts by itself if it
    -- crashes (important: it owns the lock screen). The service needs these
    -- variables, so they are imported first, in the same shell command.
    hl.exec_cmd(
        "dbus-update-activation-environment --systemd"
        .. " WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE"
        .. " HYPRLAND_INSTANCE_SIGNATURE QT_QPA_PLATFORM"
        .. " && systemctl --user restart quietloop.service"
    )

    hl.exec_cmd("systemctl --user start hyprpolkitagent")              -- password prompts for apps
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")   -- saved passwords
end)
