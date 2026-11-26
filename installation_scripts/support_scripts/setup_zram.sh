#!/usr/bin/env bash
# Compressed swap in RAM (zram) instead of a swap file/partition.
#
# Creates a zstd-compressed zram swap device of half the RAM size, tunes the
# kernel to prefer it, and disables zswap (it would double-compress pages in
# front of zram). Safe to re-run. Works on Manjaro and Ubuntu.
#
# Note: if the kernel was upgraded without a reboot, the zram module of the
# running kernel is gone and /dev/zram0 times out. Reboot and it comes up.

set -euo pipefail

. "$(dirname "$0")/../helper_functions.sh"
check_distro

if [ "$DISTRO" = "MANJARO" ]; then
    install zram-generator
else
    install systemd-zram-generator
fi

echo "Configuring zram..."

sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
EOF

# Recommended for zram on the Arch wiki: swapping to RAM is cheap, so prefer
# it over dropping file cache and don't read ahead from swap.
sudo tee /etc/sysctl.d/99-zram.conf >/dev/null <<'EOF'
vm.swappiness = 180
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
vm.page-cluster = 0
EOF

sudo tee /etc/tmpfiles.d/disable-zswap.conf >/dev/null <<'EOF'
w- /sys/module/zswap/parameters/enabled - - - - 0
EOF

# Apply now, without a reboot
if [ -e /sys/module/zswap/parameters/enabled ]; then
    echo 0 | sudo tee /sys/module/zswap/parameters/enabled >/dev/null
fi
sudo sysctl --system >/dev/null
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service

zramctl
echo "zram set up"
