# Shared theme shell; noctalia's sddm hook rewrites theme.conf and copies the
# wallpaper into it on every palette switch, so it must be user-owned.
THEME=/usr/share/sddm/themes/simple-sddm-2
if [ ! -d "$THEME" ]; then
    sudo git clone https://github.com/JaKooLit/simple-sddm-2 "$THEME"
fi
[ "$(stat -c %U "$THEME")" = "$USER" ] || sudo chown -R "$USER:$USER" "$THEME"
