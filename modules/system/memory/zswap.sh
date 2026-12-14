# zswap.enabled=0: zram is the swap; zswap in front of it would compress twice.
# A prepare step only because the system phase already holds the on_change reload.
for entry in /boot/loader/entries/*.conf; do
    [ -e "$entry" ] || continue
    # Plain grep when the ESP is readable, so an up-to-date machine needs no password.
    if [ -r "$entry" ]; then read=(grep); else read=(sudo grep); fi
    if ! "${read[@]}" -q 'zswap.enabled=0' "$entry"; then
        sudo sed -i '/^options / s/$/ zswap.enabled=0/' "$entry"
        echo "added zswap.enabled=0 to $entry (takes effect after reboot)"
    fi
done
