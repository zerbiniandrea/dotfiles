# Reload sysctl drop-ins and restart earlyoom so config changes take effect
# (domus has no on-change handlers yet; both are harmless to repeat).
sudo sysctl --system >/dev/null
sudo systemctl try-restart earlyoom

# zswap.enabled=0: zram is the swap; zswap in front of it would compress twice.
for entry in /boot/loader/entries/*.conf; do
    [ -e "$entry" ] || continue
    if ! sudo grep -q 'zswap.enabled=0' "$entry"; then
        sudo sed -i '/^options / s/$/ zswap.enabled=0/' "$entry"
        echo "added zswap.enabled=0 to $entry (takes effect after reboot)"
    fi
done
