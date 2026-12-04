# Renders the gitignored theme files (hypr/noctalia.lua, rofi, hyprlock, sddm).
# Needs Hyprland; hyprland.lua normally starts noctalia at login.
if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "not inside Hyprland, skipped"; exit 0
fi
pgrep -x noctalia >/dev/null || setsid -f noctalia >/dev/null 2>&1
for _ in $(seq 20); do   # wait up to ~10s for its IPC to come up
    if noctalia msg templates-apply >/dev/null 2>&1; then
        hyprctl reload >/dev/null
        exit 0
    fi
    sleep 0.5
done
echo "noctalia didn't answer; run: noctalia msg templates-apply" >&2
exit 1
