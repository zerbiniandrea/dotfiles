changed=0
for l in en_US en_GB it_IT; do
    if grep -q "^#${l}\.UTF-8 UTF-8" /etc/locale.gen; then
        sudo sed -i "s/^#${l}\.UTF-8 UTF-8/${l}.UTF-8 UTF-8/" /etc/locale.gen
        changed=1
    fi
done
[ "$changed" -eq 0 ] || sudo locale-gen
