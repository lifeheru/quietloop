#!/usr/bin/env bash
# quietloop installer for Arch Linux.
#
#   git clone git@github.com:lifeheru/quietloop.git
#   cd quietloop && ./install.sh
#
# It installs the packages, copies the configs into ~/.config (anything that was
# there before is moved to a backup folder first) and registers the shell service.
# Flags:  --check          only print versions and what is missing
#         --no-packages    skip pacman, only copy the configs
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/quietloop"
BACKUP="$CONFIG/quietloop-backup-$(date +%Y%m%d-%H%M%S)"

# Why each package is here:
#   hyprland, xdg-desktop-portal-hyprland   compositor (Lua config needs 0.55+), portals
#   quickshell                              draws the island, lock screen, wallpaper
#   hyprshot, hyprpicker, grim, slurp       screenshots (+ freeze while selecting)
#   wl-clipboard, jq, libnotify             hyprshot's own dependencies
#   hyprpolkitagent, gnome-keyring          password prompts, saved passwords
#   brightnessctl, playerctl, wireplumber   brightness, media keys, volume (wpctl)
#   foot, nemo                              terminal, file manager (Super+Q / Super+E)
#   inter-font                              the one typeface
PACKAGES=(hyprland xdg-desktop-portal-hyprland quickshell hyprshot hyprpicker grim slurp
          wl-clipboard jq libnotify hyprpolkitagent gnome-keyring brightnessctl playerctl
          wireplumber foot nemo inter-font)
OPTIONAL=(hyprshutdown)   # clean log out; falls back to hyprctl without it
MIN_HYPRLAND=0.55.0
MIN_QUICKSHELL=0.2.1

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

# Version without the pkgrel, e.g. 0.56.2-2 -> 0.56.2
installed_version() { pacman -Q "$1" 2>/dev/null | awk '{sub(/-[0-9]+$/, "", $2); print $2}'; }

check_min() {
    local pkg="$1" min="$2" have
    have="$(installed_version "$pkg")"
    if [[ -z "$have" ]]; then warn "$pkg is not installed"; return 1; fi
    if (( $(vercmp "$have" "$min") < 0 )); then
        warn "$pkg $have is older than $min — run: sudo pacman -Syu"
        return 1
    fi
    info "$pkg $have (>= $min)"
}

check() {
    local ok=0
    check_min hyprland "$MIN_HYPRLAND" || ok=1
    check_min quickshell "$MIN_QUICKSHELL" || ok=1
    local p
    for p in "${PACKAGES[@]}"; do
        pacman -Qq "$p" >/dev/null 2>&1 || { warn "missing: $p"; ok=1; }
    done
    return "$ok"
}

backup_path() {
    local dst="$1"
    mkdir -p "$BACKUP"
    local base target n=1
    base="$(basename "$dst")"
    target="$BACKUP/$base"
    while [[ -e "$target" || -L "$target" ]]; do
        target="$BACKUP/$base.$n"
        n=$((n + 1))
    done
    mv "$dst" "$target"
    warn "moved old $dst to $target"
}

# copy_path SOURCE TARGET: replace TARGET with a real copy of SOURCE.
# Existing copies are left alone when identical; changed ones are backed up.
copy_path() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" ]]; then
        rm "$dst"
        info "removed old symlink: $dst"
    elif [[ -e "$dst" ]]; then
        if [[ -f "$src" && -f "$dst" ]] && cmp -s "$src" "$dst"; then
            info "up to date: $dst"
            return
        fi
        if [[ -d "$src" && -d "$dst" ]] && diff -qr "$src" "$dst" >/dev/null 2>&1; then
            info "up to date: $dst"
            return
        fi
        backup_path "$dst"
    fi

    cp -a "$src" "$dst"
    info "copied $dst"
}

# verify_copy SOURCE TARGET: make sure TARGET is a real copy of SOURCE.
verify_copy() {
    local src="$1" dst="$2"
    [[ -L "$dst" ]] && die "install is still a symlink: $dst"
    if [[ -d "$src" ]]; then
        [[ -d "$dst" ]] || die "missing copied directory: $dst"
        diff -qr "$src" "$dst" >/dev/null 2>&1 || die "copied directory differs from source: $dst"
    else
        [[ -f "$dst" ]] || die "missing copied file: $dst"
        cmp -s "$src" "$dst" || die "copied file differs from source: $dst"
    fi
    info "verified copy: $dst"
}

# Check the copied files in a running Hyprland session, if there is one.
live_check() {
    if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] \
        || ! command -v hyprctl >/dev/null 2>&1 \
        || ! hyprctl version >/dev/null 2>&1; then
        info "no running Hyprland session; skipping live check"
        return 0
    fi

    info "reloading Hyprland..."
    hyprctl reload >/dev/null

    local errors
    errors="$(hyprctl configerrors 2>/dev/null || true)"
    if [[ -n "$errors" ]]; then
        warn "Hyprland reported config errors:"
        printf '%s\n' "$errors" >&2
        return 1
    fi
    info "Hyprland config: no errors"

    if ! systemctl --user restart quietloop.service; then
        warn "could not restart quietloop.service"
        return 1
    fi

    local i
    for i in {1..24}; do
        sleep 0.25
        if systemctl --user is-active --quiet quietloop.service \
            && hyprctl layers 2>/dev/null | grep -q 'namespace: quietloop-island' \
            && hyprctl layers 2>/dev/null | grep -q 'namespace: quietloop-wallpaper'; then
            info "quietloop is running and its layers are present"
            return 0
        fi
    done

    warn "quietloop did not come up cleanly"
    systemctl --user status quietloop.service --no-pager -l >&2 || true
    journalctl --user -u quietloop.service -n 20 --no-pager >&2 || true
    return 1
}

install_packages() {
    [[ $EUID -ne 0 ]] || die "run as your normal user, not root (sudo is used where needed)"
    command -v pacman >/dev/null || die "this installer is for Arch Linux"

    local missing=() p
    for p in "${PACKAGES[@]}"; do
        pacman -Si "$p" >/dev/null 2>&1 || missing+=("$p")
    done
    (( ${#missing[@]} == 0 )) || die "not found in your repos: ${missing[*]} (is your system up to date? sudo pacman -Syu)"

    info "installing packages (Arch does not support partial upgrades: update first if unsure)"
    sudo pacman -S --needed "${PACKAGES[@]}"

    for p in "${OPTIONAL[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then sudo pacman -S --needed "$p"; else warn "optional $p not in repos, skipped"; fi
    done
}

main() {
    case "${1:-}" in
        --check) check; exit $? ;;
        --no-packages) ;;
        "") install_packages ;;
        *) die "unknown flag: $1" ;;
    esac

    check || die "fix the above and run ./install.sh again"

    copy_path "$REPO/hypr/hyprland.lua"            "$CONFIG/hypr/hyprland.lua"
    copy_path "$REPO/hypr/conf"                    "$CONFIG/hypr/conf"
    copy_path "$REPO/quickshell"                   "$CONFIG/quickshell/quietloop"
    copy_path "$REPO/systemd/quietloop.service"    "$CONFIG/systemd/user/quietloop.service"

    # Global colour-scheme assets are real copies, never symlinks.
    mkdir -p "$CONFIG/quietloop" "$HOME/.local/bin"
    copy_path "$REPO/themes"                       "$CONFIG/quietloop/themes"
    copy_path "$REPO/themed"                       "$CONFIG/quietloop/themed"
    copy_path "$REPO/bin/quietloop-theme"           "$HOME/.local/bin/quietloop-theme"

    verify_copy "$REPO/hypr/hyprland.lua"          "$CONFIG/hypr/hyprland.lua"
    verify_copy "$REPO/hypr/conf"                  "$CONFIG/hypr/conf"
    verify_copy "$REPO/quickshell"                 "$CONFIG/quickshell/quietloop"
    verify_copy "$REPO/systemd/quietloop.service"  "$CONFIG/systemd/user/quietloop.service"
    verify_copy "$REPO/themes"                     "$CONFIG/quietloop/themes"
    verify_copy "$REPO/themed"                     "$CONFIG/quietloop/themed"
    verify_copy "$REPO/bin/quietloop-theme"         "$HOME/.local/bin/quietloop-theme"

    # Colour file the island rewrites; seeded once, never overwritten.
    if [[ ! -e "$CONFIG/hypr/quietloop-colors.lua" ]]; then
        cp "$REPO/hypr/colors.default.lua" "$CONFIG/hypr/quietloop-colors.lua"
        info "created $CONFIG/hypr/quietloop-colors.lua"
    fi

    mkdir -p "$STATE" "$CONFIG/quietloop/user-themes" "$CONFIG/quietloop/user-themed" \
             "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots"

    # Seed the generated theme once; on later reinstalls, preserve current/ and
    # refresh the active theme in place.
    if [[ ! -f "$CONFIG/quietloop/current/theme.name" ]]; then
        seed_name="gruvbox"
        if [[ -f "$STATE/state.json" ]] && command -v jq >/dev/null 2>&1; then
            saved_name="$(jq -r '.palette // empty' "$STATE/state.json" 2>/dev/null || true)"
            [[ -n "$saved_name" ]] && seed_name="$saved_name"
        fi
        if ! "$HOME/.local/bin/quietloop-theme" list --ids | grep -Fxq "$seed_name"; then
            seed_name="anime"
        fi
        QUIETLOOP_THEME_NO_RELOAD=1 "$HOME/.local/bin/quietloop-theme" set "$seed_name"
    else
        QUIETLOOP_THEME_NO_RELOAD=1 "$HOME/.local/bin/quietloop-theme" refresh
    fi

    systemctl --user daemon-reload || warn "could not reach systemd --user (fine if not in a session yet)"

    live_check || die "files were copied, but the live check failed (see above)"

    info "done."
    cat <<MSG

Next:
  1. Put wallpapers in ~/Pictures/wallpapers
  2. If you installed outside a Hyprland session, log in to Hyprland or run:
       hyprctl reload && systemctl --user restart quietloop
  3. Super + Space opens the launcher, Super + W the wallpapers.
     Keys: $REPO/docs/KEYBINDINGS.md
Logs:  systemctl --user restart quietloop && journalctl --user -u quietloop -f
MSG
}

main "$@"
