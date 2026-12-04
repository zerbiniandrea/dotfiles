# Dotfiles

A [domus](https://github.com/zerbiniandrea/domus) config for this Arch + Hyprland desktop.
Each folder under `modules/` is one intent, described in its `module.toml`.

## Installation

On a fresh Arch install:

```bash
curl -LsSf https://github.com/zerbiniandrea/domus/releases/latest/download/domus-installer.sh | sh
cd ~ && domus init git@github.com:zerbiniandrea/dotfiles.git   # clones into ~/dotfiles
domus apply
```

Then reboot (zram, kernel params), log into Hyprland and run `domus apply` once more:
the `session` steps (dark mode, Noctalia theme files) only run inside a desktop session.

