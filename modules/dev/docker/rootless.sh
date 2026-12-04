# Needs subordinate ids; the system daemon stays off.
if ! grep -q "^$USER:" /etc/subuid; then
    sudo usermod --add-subuids 231072-296607 --add-subgids 231072-296607 "$USER"
fi
for u in docker.service docker.socket; do
    if systemctl is-enabled -q "$u" 2>/dev/null; then sudo systemctl disable --now "$u"; fi
done
