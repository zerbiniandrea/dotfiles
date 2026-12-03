#!/bin/bash
# Bring this machine's base system in line with ~/dotfiles/system.
# Safe to re-run: every step checks before changing anything.
# Run as your user (not root); it calls sudo where needed.
#
#   system/apply.sh            everything
#   system/apply.sh --no-pkgs  skip package installs
#
# Every tweak below carries a comment saying WHY it exists. Keep it that way.

set -euo pipefail
cd "$(dirname "$0")"
SYS="$PWD"
DOTFILES="$(dirname "$SYS")"

[ "$(id -u)" -ne 0 ] || { echo "run as your user, not root" >&2; exit 1; }

INSTALL_PKGS=1
[ "${1:-}" = "--no-pkgs" ] && INSTALL_PKGS=0

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

# shellcheck source=packages.sh
source packages.sh

# ---------------------------------------------------------------- tweaks
# One-line edits to package-owned files: done with sed so pacman's own
# changes to these files keep flowing in (no full-file copy to go stale).

step "pacman.conf"
# Color: readable output. multilib: Steam, Wine, lib32 Vulkan.
sudo sed -i 's/^#Color$/Color/' /etc/pacman.conf
sudo sed -i '/^#\[multilib\]$/{s/^#//;n;s/^#//}' /etc/pacman.conf

step "locales"
# en_US messages, en_GB dates (Monday first, 24h), it_IT for the rest.
# Picked by .config/locale.conf.
LOCALES_CHANGED=0
for l in en_US en_GB it_IT; do
    if grep -q "^#${l}\.UTF-8 UTF-8" /etc/locale.gen; then
        sudo sed -i "s/^#${l}\.UTF-8 UTF-8/${l}.UTF-8 UTF-8/" /etc/locale.gen
        LOCALES_CHANGED=1
    fi
done
[ "$LOCALES_CHANGED" -eq 0 ] || sudo locale-gen

# ---------------------------------------------------------------- packages
if [ "$INSTALL_PKGS" -eq 1 ]; then
    step "core packages"
    sudo pacman -S --needed "${PACMAN[@]}"

    step "AUR packages"
    if ! command -v paru >/dev/null; then
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
        (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi
    paru -S --needed "${AUR[@]}"

    step "flatpaks"
    flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install --user -y --noninteractive flathub "${FLATPAK[@]}"
fi

# ---------------------------------------------------------------- /etc files
step "/etc files"
CHANGED=()
while IFS= read -r -d '' src; do
    dest="/${src#./}"
    if ! sudo cmp -s "$src" "$dest" 2>/dev/null; then
        sudo install -Dm644 "$src" "$dest"
        CHANGED+=("$dest")
        echo "  installed $dest"
    fi
done < <(cd "$SYS" && find ./etc -type f -print0)

for f in "${CHANGED[@]}"; do
    case "$f" in
        /etc/sysctl.d/*)          sudo sysctl --load="$f" >/dev/null ;;
        /etc/default/earlyoom)    sudo systemctl try-restart earlyoom ;;
        /etc/systemd/zram-generator.conf) echo "  zram: takes effect after reboot" ;;
    esac
done

# ---------------------------------------------------------------- boot
step "kernel parameters"
# zswap.enabled=0: zram is the swap; zswap in front of it would compress twice.
for entry in /boot/loader/entries/*.conf; do
    [ -e "$entry" ] || continue
    if ! sudo grep -q 'zswap.enabled=0' "$entry"; then
        sudo sed -i '/^options / s/$/ zswap.enabled=0/' "$entry"
        echo "  added zswap.enabled=0 to $entry"
    fi
done

# ---------------------------------------------------------------- networking
step "networking"
# archinstall can leave systemd-networkd enabled; it fights NetworkManager.
for u in systemd-networkd.service systemd-networkd.socket systemd-network-generator.service; do
    if systemctl is-enabled -q "$u" 2>/dev/null; then
        sudo systemctl disable --now "$u"
    fi
done

# ---------------------------------------------------------------- docker
step "rootless docker"
# Docker runs as a user daemon (2026-09): no root-owned files in projects,
# no docker group = root. Needs subordinate ids; system daemon stays off.
if ! grep -q "^$USER:" /etc/subuid; then
    sudo usermod --add-subuids 231072-296607 --add-subgids 231072-296607 "$USER"
fi
for u in docker.service docker.socket; do
    if systemctl is-enabled -q "$u" 2>/dev/null; then
        sudo systemctl disable --now "$u"
    fi
done

# ---------------------------------------------------------------- dotfiles
# Before units: the user timers/services live in the stowed files.
step "stow"
# Files already in the way (skel's .bashrc, configs apps write on first
# launch) are adopted into the repo, saved as a patch, then replaced by the
# repo version. Needs a clean repo or the checkout would eat local edits.
if ! git -C "$DOTFILES" diff --quiet; then
    echo "dotfiles repo has uncommitted changes: commit or stash, then re-run" >&2
    exit 1
fi
(cd "$DOTFILES" && stow --adopt .)
if ! git -C "$DOTFILES" diff --quiet; then
    patch_file="$HOME/stow-adopted-$(date +%Y%m%d-%H%M%S).patch"
    git -C "$DOTFILES" diff >"$patch_file"
    git -C "$DOTFILES" checkout -- .
    echo "  replaced existing files with the repo version; what was there: $patch_file"
fi

# ---------------------------------------------------------------- units
step "systemd units"
# Only ever enable here. `systemctl --user disable` on a stowed unit deletes
# the stow symlink itself, so never script disables for user units.
for unit in "${SYSTEM_UNITS[@]}"; do
    systemctl is-enabled -q "$unit" 2>/dev/null || sudo systemctl enable --now "$unit"
done
for unit in "${USER_UNITS[@]}"; do
    systemctl --user is-enabled -q "$unit" 2>/dev/null || systemctl --user enable --now "$unit"
done

# ---------------------------------------------------------------- sddm theme
step "sddm theme"
# Shared theme shell; noctalia's sddm hook rewrites theme.conf and copies the
# wallpaper into it on every palette switch, so it must be user-owned.
THEME=/usr/share/sddm/themes/simple-sddm-2
if [ ! -d "$THEME" ]; then
    sudo git clone https://github.com/JaKooLit/simple-sddm-2 "$THEME"
fi
[ "$(stat -c %U "$THEME")" = "$USER" ] || sudo chown -R "$USER:$USER" "$THEME"

# ---------------------------------------------------------------- user prefs
step "desktop preferences"
# prefer-dark: portal signal for dark Zen/Firefox content + devtools.
# Adwaita: GTK3 dialogs (file picker); dark via gtk-3.0/settings.ini.
# Not "Adwaita-dark": no such theme on disk, dark comes from prefer-dark +
# gtk-application-prefer-dark-theme=1. Portal needs hyprland-session.target.
# Needs a session bus: from a bare TTY this may fail, so re-run inside Hyprland.
if gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null &&
   gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita' 2>/dev/null; then
    :
else
    echo "  skipped: no desktop session, re-run apply.sh inside Hyprland"
fi

# Zen: force native Wayland (XWayland broke clipboard images, 2026-02).
flatpak override --user --nosocket=x11 --nosocket=fallback-x11 app.zen_browser.zen 2>/dev/null || true

# ---------------------------------------------------------------- theme
step "noctalia templates"
# Renders the gitignored theme files (hypr/noctalia.lua, rofi, hyprlock, sddm).
# After the sddm theme step: its hook writes into that theme dir.
# Needs a Wayland session; hyprland.lua normally starts noctalia at login.
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    pgrep -x noctalia >/dev/null || setsid -f noctalia >/dev/null 2>&1
    rendered=0
    for _ in $(seq 20); do   # wait up to ~10s for its IPC to come up
        if noctalia msg templates-apply >/dev/null 2>&1; then rendered=1; break; fi
        sleep 0.5
    done
    if [ "$rendered" -eq 1 ]; then
        hyprctl reload >/dev/null
    else
        echo "  noctalia didn't answer; run: noctalia msg templates-apply" >&2
    fi
else
    echo "  skipped: not inside Hyprland, re-run apply.sh from there"
fi

printf '\n\033[1;32mdone.\033[0m\n'
