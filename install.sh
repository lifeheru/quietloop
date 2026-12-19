#!/usr/bin/env bash
# quietloop installer for Arch Linux.
#
#   git clone git@github.com:lifeheru/quietloop.git
#   cd quietloop && ./install.sh
#
# It installs the packages, links the configs into ~/.config (anything that was
# there is moved to a backup folder first) and registers the shell service.
# Flags:  --check          only print versions and what is missing
#         --no-packages    skip pacman, only link the configs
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

# link SOURCE TARGET: replace TARGET with a symlink to SOURCE, keeping a backup.
link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        info "already linked: $dst"
        return
    fi
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP"
        mv "$dst" "$BACKUP/$(basename "$dst")"
        warn "moved old $dst to $BACKUP/"
    fi
    ln -s "$src" "$dst"
    info "linked $dst"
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

    link "$REPO/hypr/hyprland.lua"            "$CONFIG/hypr/hyprland.lua"
    link "$REPO/hypr/conf"                    "$CONFIG/hypr/conf"
    link "$REPO/quickshell"                   "$CONFIG/quickshell/quietloop"
    link "$REPO/systemd/quietloop.service"    "$CONFIG/systemd/user/quietloop.service"

    # Colour file the island rewrites; seeded once, never overwritten.
    if [[ ! -e "$CONFIG/hypr/quietloop-colors.lua" ]]; then
        cp "$REPO/hypr/colors.default.lua" "$CONFIG/hypr/quietloop-colors.lua"
        info "created $CONFIG/hypr/quietloop-colors.lua"
    fi

    mkdir -p "$STATE" "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots"

    systemctl --user daemon-reload || warn "could not reach systemd --user (fine if not in a session yet)"

    info "done."
    cat <<MSG

Next:
  1. Put wallpapers in ~/Pictures/wallpapers
  2. Log in to Hyprland (start-hyprland), or if already inside:
       hyprctl reload && systemctl --user restart quietloop
  3. Super + Space opens the launcher, Super + W the wallpapers.
     Keys: $REPO/docs/KEYBINDINGS.md
Logs:  journalctl --user -u quietloop -f
MSG
}

main "$@"
