# Reload sysctl drop-ins and restart earlyoom so config changes take effect.
sudo sysctl --system >/dev/null
sudo systemctl try-restart earlyoom
