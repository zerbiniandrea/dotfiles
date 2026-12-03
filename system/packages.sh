# What the base system needs, sourced by apply.sh.
# Apps you install when needed (discord, gimp, steam…) don't belong here.
# List what you use directly, not what comes along as a dependency.

PACMAN=(
    # base / boot
    base base-devel linux linux-lts linux-headers linux-firmware amd-ucode efibootmgr
    zram-generator earlyoom pacman-contrib man-db
    openssh unzip wget rsync git stow

    # graphics (AMD); lib32 for Steam/Wine
    vulkan-radeon lib32-mesa lib32-vulkan-radeon

    # audio
    pipewire-alsa pipewire-jack pipewire-pulse wireplumber gst-plugin-pipewire

    # network / bluetooth
    networkmanager bluez bluez-utils

    # desktop
    hyprland hypridle hyprlock hyprpicker hyprsunset
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk   # dark mode + GTK file picker; explicit so it never depends on nautilus
    qt5-wayland qt6-wayland
    noctalia sddm qt6-virtualkeyboard
    kitty rofi nautilus ffmpegthumbnailer imv mpv
    libnotify                # notify-send in .bin scripts
    brightnessctl ddcutil playerctl power-profiles-daemon
    wl-clipboard wl-clip-persist grim slurp gpu-screen-recorder
    xorg-xrdb                # .Xresources Xft.dpi for XWayland apps (Steam/Spotify scaling)
    solaar                   # mouse-battery-check
    flatpak
    fuse2                    # AppImages

    # fonts
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra
    # noto-fonts stays explicit: on a fresh install pacman otherwise asks which
    # package should provide ttf-font (default would be gnu-free-fonts)

    # shell / cli
    zsh zsh-completions starship fastfetch tmux
    bat btop fd fzf jq ripgrep direnv

    # dev
    neovim
    tree-sitter-cli          # nvim-treesitter needs it to build parsers
    stylua lua-language-server
    fnm go rust clang cmake python-pipx github-cli
    docker docker-compose    # CLI only; the daemon runs rootless (see AUR + apply.sh)

    # backup / secrets
    rclone syncthing keepassxc age gocryptfs
)

# paru itself is bootstrapped by apply.sh
AUR=(
    docker-rootless-extras
    visual-studio-code-bin
)

FLATPAK=(
    app.zen_browser.zen
    com.github.tchx84.Flatseal
)

SYSTEM_UNITS=(
    NetworkManager.service
    bluetooth.service
    sddm.service
    earlyoom.service
    systemd-resolved.service
    systemd-timesyncd.service
    fstrim.timer
)

USER_UNITS=(
    docker.socket            # rootless docker
    syncthing.service
    mouse-battery-check.timer
    backup@keepass.timer
    backup@wow.timer
)
