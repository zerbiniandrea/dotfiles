# Dotfiles

## Installation

On a fresh Arch install:

```bash
sudo pacman -S git stow
git clone https://github.com/zerbiniandrea/dotfiles/ ~/dotfiles
~/dotfiles/system/apply.sh
```

`apply.sh` is idempotent (safe to re-run): it installs the base packages from `packages.sh`, puts `system/etc/` into `/etc`, enables the services and runs `stow .`. Each step is commented in the script with why it exists.

Then reboot (zram, kernel params), log into Hyprland and run `apply.sh` once more: the steps that need a desktop session (dark mode, Noctalia theme files) skip themselves from a bare TTY.

### Keeping it tracked

Every change made to the system outside `~` belongs in `system/`, with a comment saying why:

| Change                                  | Where                                                 |
| --------------------------------------- | ----------------------------------------------------- |
| new config file in `/etc`               | `system/etc/<same path>`, prefer `*.d/` drop-ins      |
| one-line edit of a package's config     | a `sed` line in `apply.sh`                            |
| kernel param, `usermod`, other commands | `apply.sh`                                            |
| service/timer to enable                 | `SYSTEM_UNITS` / `USER_UNITS` in `system/packages.sh` |
| package the base desktop needs          | `PACMAN` / `AUR` / `FLATPAK` in `system/packages.sh`  |

### When the desktop freezes

earlyoom should kill the culprit at 5% free RAM. If it doesn't: **Alt+SysRq+F** forces the OOM killer. Test that SysRq works with **Alt+SysRq+H** (prints help to `journalctl -k`).

## Managing Dotfiles

### Remove all configurations

```bash
stow -D .
```

### Reinstall configurations

```bash
stow -R .
```

## Troubleshooting

### Existing Files Conflict

If you encounter conflicts with existing files:

```bash
# Backup existing configs
mkdir ~/config-backup
mv ~/.config/fish ~/config-backup/

# Then restow
stow .
```

### Verify Symlinks

Check that symlinks were created correctly:

```bash
ls -la ~ | grep "\->"
```

## Updating

To update your dotfiles:

```bash
cd ~/dotfiles
git pull
stow -R .  # Restow to apply any structural changes
```
