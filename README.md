# quietloop

A minimal Hyprland desktop for Arch Linux. One black pill at the top of the screen
grows into whatever you ask for, then shrinks back. No border, only a soft shadow.

```
git clone git@github.com:lifeheru/quietloop.git
cd quietloop
bash install.sh
```

Then put wallpapers in `~/Pictures/wallpapers`, log in to Hyprland and press `Super + Space`.
Already inside Hyprland? `hyprctl reload && systemctl --user restart quietloop`.

## What it does

| Page | Key | |
|---|---|---|
| Launcher | `Super + Space` | type, `Enter` starts the app |
| Clock + now playing | `Super + I` | |
| Music | `Super + M` | previous / next / play-pause |
| Calendar | `Super + ;` | |
| Wallpapers | `Super + W` | carousel over `~/Pictures/wallpapers` |
| Colour scheme | `Super + Shift + W` | applies a global theme to the island, Hyprland, terminals, GTK apps and more |
| Screenshot | `Super + P` | area, window or screen (hyprshot) |
| Lock | `Super + Esc` | just type your password, dots fill the pill |
| Power | `Super + Shift + Esc` | sleep, log out, lock, restart, shut down |

Everything is on a 60% keyboard: no F-row, no numpad, no arrow keys. The full keymap,
including window and workspace keys, is in [docs/KEYBINDINGS.md](docs/KEYBINDINGS.md).

## How it fits together

```
hypr/                     Hyprland (Lua config, 0.55+)
  hyprland.lua            loads each module separately
  conf/binds/island.lua   Super+key  ->  global shortcut "quickshell:<name>"
  conf/appearance.lua     reads colours from ~/.config/hypr/quietloop-colors.lua
  conf/autostart.lua      starts quietloop.service
quickshell/               the whole shell, one process (qs -c quietloop)
  Shortcuts.qml           receives the keys above, tells Nav which page to open
  Island.qml              the pill: size, fade, keyboard, click-outside-to-close
  pages/*.qml             one file per page
  Lock.qml                lock screen (ext-session-lock + PAM)
  Wallpaper.qml           background, cross-fades
  core/                   Theme (colours, sizes), Store (saved choices), Nav, Media, Actions
systemd/quietloop.service restarts the shell if it crashes
```

## Global colour schemes

quietloop uses an Omarchy-style palette system:

```
themes/<name>/colors.toml       palette values (16 terminal colours, foreground, background, accent)
themed/*.tpl                    reusable app templates
~/.config/quietloop/current/    atomically generated active theme and catalog
~/.local/bin/quietloop-theme    list / current / set / refresh / wire / sync-browser
```

Changing a theme with `Super + Shift + W` regenerates the active files and wires
Hyprland, foot, Kitty, Alacritty, mako, fuzzel, GTK3/4, Zed, Neovim/Vim, btop,
OpenCode and Chromium/Brave policy targets. Running apps are refreshed where
supported. User palettes belong in `~/.config/quietloop/user-themes/<name>/` and
user templates in `~/.config/quietloop/user-themed/`; theme files override templates.

Useful commands:

```bash
quietloop-theme list
quietloop-theme set rose-pine
quietloop-theme refresh
quietloop-theme current
quietloop-theme sync-browser   # asks for sudo if browser policy directories need it
```

Set `QUIETLOOP_THEME_NO_RELOAD=1` for non-disruptive rendering/tests. OpenCode config files may be updated, but theme switching deliberately does not signal or stop the running OpenCode/OpenCode CLI process.

Chromium/Brave browser policy needs `/etc/.../policies/managed` access. Run `quietloop-theme sync-browser` to install the policy when you are ready to enter sudo credentials.

`install.sh` copies these files into `~/.config`; it does not symlink them. After pulling
changes, re-run `./install.sh --no-packages` (or `./install.sh`) to update the copies.

There is no custom binary and no Python. The only scripts are `install.sh`, the Lua
config, and the Bash `bin/quietloop-theme` CLI (installed to `~/.local/bin/quietloop-theme`).

## Versions (checked 2026-12-19 on archlinux.org)

| Package | Arch `extra` | Needed |
|---|---|---|
| hyprland | 0.56.2 (0.57.2 in testing) | 0.55+ (Lua config replaced hyprlang in 0.55) |
| quickshell | 0.3.1 | 0.2.1+ |
| hyprshot | in `extra` | uses `--silent`, `--freeze`, `--clipboard-only` |

`bash install.sh --check` prints what you have. Start Hyprland with `start-hyprland`
(upstream recommends it over running `Hyprland` directly).

## If something goes wrong

* Logs: `journalctl --user -u quietloop -f`
* Quickshell reloads on file changes while you edit; otherwise `systemctl --user restart quietloop`.
* **Stuck on a red lock screen** (the shell died while locked): switch to a TTY (`Ctrl+Alt+F2`),
  log in and run `systemctl --user restart quietloop`. The shell locks itself again and
  you can type your password.
* Stuck in resize mode: `hyprctl dispatch 'hl.dsp.submap("reset")'`.
* Icons are [Lucide](https://lucide.dev) (ISC license).
