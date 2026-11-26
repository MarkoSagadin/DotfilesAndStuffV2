#!/usr/bin/env bash
# Swap the y and z keys in the English (US) keyboard layout, so that it matches
# the Slovenian QWERTZ layout.
#
# Edits the system xkb file, so it works everywhere: Hyprland, X11 and SDDM.
# Package updates overwrite that file, so on Manjaro a pacman hook re-applies
# the swap after every xkeyboard-config update. On Ubuntu re-run this script
# after xkb-data updates. Safe to re-run.
#
# Log out and back in (or restart Hyprland) to see the change.

set -euo pipefail

. "$(dirname "$0")/../helper_functions.sh"
check_distro

# On Manjaro this path is a symlink, --follow-symlinks keeps it intact.
US_LAYOUT=/usr/share/X11/xkb/symbols/us
HELPER=/usr/local/bin/swap-yz-keys

# Small helper that does the actual swap, so that the pacman hook can call it.
# Only lines that still have the original letters are changed, which makes it
# a no-op when the keys are already swapped.
sudo tee "${HELPER}" >/dev/null <<'EOF'
#!/bin/sh
exec sed -i --follow-symlinks -E \
    's/^(\s*key <AD06>\s*\{\[\s*)y,(\s*)Y/\1z,\2Z/; s/^(\s*key <AB01>\s*\{\[\s*)z,(\s*)Z/\1y,\2Y/' \
    /usr/share/X11/xkb/symbols/us
EOF
sudo chmod 755 "${HELPER}"

echo "Swapping y and z in ${US_LAYOUT}..."
sudo "${HELPER}"

if [ "$DISTRO" = "MANJARO" ]; then
    echo "Installing pacman hook to keep the swap after updates..."
    sudo mkdir -p /etc/pacman.d/hooks
    sudo tee /etc/pacman.d/hooks/swap-yz-keys.hook >/dev/null <<EOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = xkeyboard-config

[Action]
Description = Swapping y and z keys in the US keyboard layout...
When = PostTransaction
Exec = ${HELPER}
EOF
fi

grep -nE 'key <(AD06|AB01)>\s*\{\[\s*[yz],' "${US_LAYOUT}" | head -2
echo "y and z swapped"
