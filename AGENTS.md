# AGENTS.md

Guidance for coding agents (OpenCode, OpenAI Codex/ChatGPT, Claude Code, etc.).
Read this before changing anything. Keep it up to date when behavior changes.

## Project

`quietloop` is a minimal Hyprland + Quickshell desktop for Arch Linux. There is
no custom binary and no Python; the only code is QML, Lua config,
`install.sh`, and the Bash `bin/quietloop-theme` CLI.

Main pieces:

- `quickshell/core/Store.qml` — persisted state (`palette`, `wallpaper`, paths)
- `quickshell/core/Nav.qml` — current page, screen, search query
- `quickshell/Island.qml` — top island/bar and expanded pages
- `quickshell/Shortcuts.qml` — Hyprland global shortcuts
- `quickshell/pages/*.qml` — one page per file
- `quickshell/Lock.qml` — session lock + PAM
- `hypr/conf/binds/island.lua` — Super bindings for `quickshell:<name>`

## Install model: copies, never symlinks

`install.sh` **copies** the managed files into `~/.config`:

- `hypr/hyprland.lua` -> `~/.config/hypr/hyprland.lua`
- `hypr/conf/` -> `~/.config/hypr/conf/`
- `quickshell/` -> `~/.config/quickshell/quietloop/`
- `systemd/quietloop.service` -> `~/.config/systemd/user/quietloop.service`
- `themes/` -> `~/.config/quietloop/themes/`
- `themed/` -> `~/.config/quietloop/themed/`
- `bin/quietloop-theme` -> `~/.local/bin/quietloop-theme`

Do **not** reintroduce symlinks in `install.sh`. The user explicitly asked for
real copies so the repo checkout is not linked into the live desktop.

- Existing old symlinks are removed and replaced with copies.
- Existing real copies are left alone when identical; changed ones are backed
  up to `~/.config/quietloop-backup-<timestamp>/` before replacing.
- After copying, `install.sh` verifies each destination is a real file/directory
  matching the repo source.
- In a running Hyprland session, `install.sh` then runs `hyprctl reload`, checks
  `hyprctl configerrors`, restarts `quietloop.service`, and verifies the
  `quietloop-island` and `quietloop-wallpaper` layers appear.
- `~/.config/hypr/quietloop-colors.lua` is a compatibility mirror; the generated
  active theme in `~/.config/quietloop/current/theme/hypr-colors.lua` is preferred.
- The theme installer seeds `current/` once from Store.palette (or gruvbox/anime)
  and later refreshes in place. Never replace `current/theme` with symlinks.
- Do not touch unrelated pre-existing `~/.config/hypr/hyprlock.conf` or
  `~/.config/systemd/user/hex.service`.

Because Quickshell runs from `~/.config/quickshell/quietloop`, edits in this
repo do not update the live shell until you run:

```bash
./install.sh --no-packages
```

(That still runs package checks; packages are already installed on this
machine.)

## Critical invariants and why

1. **Persisted state singleton is `Store`, not `State`.**
   `quickshell/core/Store.qml` was renamed from `State.qml` because QML silently
   resolved `State` to QtQuick's built-in `State` type. That broke defaults,
   `configHome`, `stateDir`, and writing `~/.local/state/quietloop/state.json`.
   Update `qmldir` and all references if touching this.

2. **`Island.qml` must keep `WlrLayershell.keyboardFocus: WlrKeyboardFocus.None`.**
   The island uses `HyprlandFocusGrab` to own the keyboard and close on outside
   clicks. On Hyprland 0.57, changing a layer surface to `Exclusive` keyboard
   focus makes Hyprland cancel the active seat grab (`setGrab(nullptr)`), which
   emits `onCleared` and immediately closes every page. The focus grab itself
   focuses the island surface; do not restore the conditional `Exclusive` focus.

3. **`Shortcuts.qml` must import `Quickshell` and initialize `Hyprland`.**
   `Scope` comes from `Quickshell`; missing the import made the shell crash-loop
   with `Scope is not a type`. The `readonly property var focusedMonitor:
   Hyprland.focusedMonitor` forces the Hyprland IPC singleton to connect at
   startup; otherwise the first shortcut sees `focusedMonitor === null`.
   `Nav.open()` also falls back to the focused monitor list or
   `Quickshell.screens[0]` so an empty screen name never opens on all monitors.

4. **The island is a top bar with a reserved strip.**
   `Island.qml` uses `exclusionMode: ExclusionMode.Normal` and
   `exclusiveZone: Theme.gap + Theme.collapsedH + Theme.gap` (currently 46px) in
   both collapsed and expanded states. This reserves space so tiled/maximized
   windows sit below the island instead of being covered by it. Keep the same
   reserved height while expanded so windows do not jump/resize when a page
   opens. Expanded pages still use `WlrLayer.Overlay` to overlay apps.

5. **App icon resolution needs the direct-directory fallback.**
   `LauncherPage.qml` scans direct icon files in `$XDG_DATA_HOME/icons`,
   `~/.icons`, and `$XDG_DATA_DIRS/{icons,pixmaps}` with `FolderListModel`.
   `Quickshell.iconPath()` alone misses icons stored directly under
   `~/.local/share/icons/` (for example `ai.opencode.png` with
   `Icon=ai.opencode`), falling back to the blue generic executable icon.
   Absolute icon paths must be prefixed with `file://`; otherwise QML resolves
   `/usr/share/pixmaps/Foo.png` as `qrc:/usr/share/pixmaps/Foo.png`.

6. **`Wallpaper.qml` must clear both image layers when `Store.wallpaper` is `""`.**
   Otherwise `back` keeps showing the previous wallpaper after clearing.

7. **Lock screen safety (`Lock.qml`).**
   PAM uses `quickshell/pam/password.conf` (`auth required pam_unix.so`) and a
   runtime flag `$XDG_RUNTIME_DIR/quietloop-locked` (`1` locked, `0` unlocked).
   Do not hot-reload/edit QML while locked: killing the shell while locked can
   lose the lock surface. If a test leaves a lock active, recover carefully by
   stopping the service, removing the flag, running `hyprctl eval
   'hl.clear_crashed_lockscreen()'`, and restarting. Do not leave the user locked
   out. For a success-path PAM test, temporarily switch to `pam_permit.so`
   while the service is stopped, restore `pam_unix.so` immediately afterward,
   and verify the config is restored.

8. **Never stop or signal the running OpenCode/OpenCode CLI process from theme switching.**
   The theme system may update `~/.config/opencode/opencode.json` and `cli.json`,
   but must not send USR2 or kill `opencode`/`opencode-cli`; doing so can terminate
   the active session and this harness connection.

9. **Global shortcut names must match between**
   `quickshell/Shortcuts.qml` (plus `Lock.qml` for `lock`) and
   `hypr/conf/binds/island.lua`.

## Verification

Run these after changes:

```bash
cd /home/heru/Projects/quietloop
bash -n install.sh
bash -n bin/quietloop-theme
QUIETLOOP_THEME_NO_RELOAD=1 ./bin/quietloop-theme set gruvbox
quietloop-theme list --ids >/dev/null
quietloop-theme current
for f in hypr/hyprland.lua hypr/conf/*.lua hypr/conf/binds/*.lua hypr/colors.default.lua; do
  luac -p "$f" || exit 1
done
./install.sh --check
./install.sh --no-packages   # copies + live reload/restart/check
hyprctl configerrors
systemctl --user is-active quietloop
hyprctl layers | grep -E 'quietloop-(island|wallpaper)'
```

Other checks:

- Reserved top zone: `hyprctl monitors -j` should show `"reserved": [0, 46, 0, 0]`
  on each monitor.
- Open pages with:
  `hyprctl dispatch 'hl.dsp.global("quickshell:launcher")'`
  (names: `launcher`, `home`, `media`, `calendar`, `wallpapers`, `colors`,
  `capture`, `power`, `lock`).
- Screenshot a monitor with `grim -o HDMI-A-1 /tmp/opencode/check.png`.
- Close a page with `wtype -k Escape`.
- **Do not use `wtype -M logo ...` for quick tests.** It can leave Super stuck
  and the next `wtype -k Escape` triggers Super+Escape = lock.
- Keep temporary debug `console.log`/`DBG` out of final QML.

## Change history (why these fixes exist)

- Added missing `import Quickshell` to `Shortcuts.qml` — fixed startup crash
  `Scope is not a type`.
- Renamed `State.qml` -> `Store.qml` and updated references/README — fixed
  collision with QtQuick `State` and restored state persistence/defaults.
- Set `WlrLayershell.keyboardFocus: None` on the island + initialized Hyprland
  IPC early + deterministic monitor fallback — fixed pages opening then closing
  and first-shortcut multi-monitor opening.
- Reserved a 46px top exclusive zone on the island — made it behave like a bar
  so apps are not covered; expanded pages remain overlays without layout jumps.
- Fixed launcher absolute icon paths (`file://`) and added direct icon directory
  scanning — fixed missing AmneziaVPN/OpenCode and similar icons.
- Fixed clearing wallpapers to also hide the old cross-fade layer.
- Replaced installer symlinks with verified copies, backups, and live
  reload/restart/layer checks.
- Added the Omarchy-style global colour scheme system (`bin/quietloop-theme`,
  `themes/`, `themed/`, generated `~/.config/quietloop/current/theme/` and
  `themes.json`). `Theme.qml` now reads colours live from the generated
  `theme.json` (watchChanges), `Actions.applyPalette` calls
  `quietloop-theme set <name>`, and `ColorsPage.qml` lists themes from the
  generated catalog. `hypr/conf/appearance.lua` prefers the generated
  `current/theme/hypr-colors.lua` with the legacy mirror as fallback.
