#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro

if [ "$DISTRO" = "MANJARO" ]; then
    echo "This script is only works on Ubuntu"
    exit
fi

SCRIPT_DIR=$(realpath $(dirname $0))

# Source cargo, it was installed at some point
source "$HOME/.cargo/env"

# Hyprland and its ecosystem (uwsm, hyprlock, hypridle, portals, waybar, swaync,
# swayosd, polkit agent), built and set up by hyprbuntu
# (https://gitlab.com/kralos/hyprbuntu). It also enables their systemd user
# services. Every option is set, so it runs without questions.
#
# It writes into ~/.config, which is mostly linked to this repo by now:
# - THEME_PREF=none: otherwise it overwrites gtk-3.0/settings.ini and puts
#   GTK_THEME and Adwaita cursors into uwsm/env (both deliberately not used)
# - uwsm/env: it only appends variables that are missing from it
# - hypr/hyprbuntu-binds.lua: example binds, not loaded, ignored by git
# - waybar, hypridle configs: only written when missing, so ours stay
#
# Hyprland's build requires libcanberra, which hyprbuntu doesn't install
# (still missing upstream as of 2026-12-20)
install libcanberra-dev
# hyprbuntu only checks for an NVIDIA GPU when NVIDIA_SETUP is unset, and with
# true it appends NVIDIA variables to uwsm/env (this repo) on any machine
install pciutils
NVIDIA_SETUP=false
if lspci | grep -qi nvidia; then
    NVIDIA_SETUP=true
fi
HYPRBUNTU_SETUP_PATH="$HOME/.local/bin"
mkdir -p "$HYPRBUNTU_SETUP_PATH"
curl -o "$HYPRBUNTU_SETUP_PATH/hyprbuntu.sh" "https://gitlab.com/kralos/hyprbuntu/-/raw/main/hyprbuntu.sh"
chmod +x "$HYPRBUNTU_SETUP_PATH/hyprbuntu.sh"
THEME_PREF=none \
    NOTIFICATION_DAEMON_PREF=swaync \
    HYPRPAPER_SETUP=false \
    HYPRLOCK_SETUP=true \
    HYPRIDLE_SETUP=true \
    HYPRSHOT_SETUP=false \
    SWAYOSD_SETUP=true \
    THUNAR_SETUP=false \
    WAYBAR_SETUP=true \
    TUIGREET_SETUP=false \
    NVIDIA_SETUP=$NVIDIA_SETUP \
    DISABLE_CONFIRM=true \
    "$HYPRBUNTU_SETUP_PATH/hyprbuntu.sh"

# Temporary build/download folder, removed when the script exits (also on errors)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

# Various things
install sway-notification-center pavucontrol

# Used by the dotfiles: clipboard history (cliphist), brightness and media keys,
# the waybar media widget (mediaplayer.py: python3-gi, gir1.2-playerctl-2.0),
# notify-send (libnotify-bin), Qt apps following the GTK theme
# (qt6-gtk-platformtheme, QT_QPA_PLATFORMTHEME=gtk3 in uwsm/env)
install cliphist brightnessctl playerctl python3-gi gir1.2-playerctl-2.0 libnotify-bin qt6-gtk-platformtheme

# phinger cursors, latest release (the apt package phinger-cursor-theme is the old
# v1.1 design and lacks some cursors). Theme name: phinger-cursors-dark.
mkdir -p ~/.local/share/icons
wget -cO- https://github.com/phisch/phinger-cursors/releases/latest/download/phinger-cursors-variants.tar.bz2 |
    tar xjf - -C ~/.local/share/icons

# kora icon theme, used by the rofi menus (not packaged for Ubuntu)
kora_tag="2.0.6"
wget -cO- "https://github.com/bikass/kora/archive/refs/tags/v${kora_tag}.tar.gz" |
    tar xzf - -C ~/.local/share/icons --strip-components=1 "kora-${kora_tag}/kora"

# Luciole file manager, from the NickH APT repository
# https://github.com/noctalia-dev/luciole/blob/main/docs/user/installation.md
wget https://pkg.noctalia.dev/deb/nickh-archive-keyring.deb
sudo dpkg -i nickh-archive-keyring.deb
sudo wget -O /etc/apt/sources.list.d/noctalia-resolute.sources \
    https://pkg.noctalia.dev/deb/noctalia-resolute.sources
sudo apt update
# gvfs + gvfs-backends: Trash and network locations
install luciole gvfs gvfs-backends

# rofi (app launcher, menus) and wlsunset (night light), from Ubuntu
install rofi wlsunset

install imagemagick
wallust_tag="3.5.2"
wallust_name="wallust-${wallust_tag}-x86_64-unknown-linux-musl-with-assets"
wget https://codeberg.org/explosion-mental/wallust/releases/download/${wallust_tag}/${wallust_name}.tar.gz
tar -xf ${wallust_name}.tar.gz
sudo mkdir -p /usr/local/share/man/man1
sudo cp ${wallust_name}/man/*.1 /usr/local/share/man/man1
sudo cp ${wallust_name}/wallust /usr/bin/

# Install wallpaper daemon
install liblz4-dev
awww_tag="v0.12.1"
git clone -b $awww_tag https://codeberg.org/LGFae/awww
cd awww
cargo build --release
sudo mv target/release/awww /usr/bin
sudo mv target/release/awww-daemon /usr/bin
cd ..

# waybar 0.16+, built from source: Ubuntu's 0.15 (installed by hyprbuntu) sends
# workspace clicks in the old dispatch format, which Hyprland's Lua config
# rejects. Installed to /usr/local, next to the apt package, which still provides
# waybar.service. Modules the config doesn't use are disabled. -Dsystemd=disabled:
# otherwise it overwrites the apt package's unit in /usr/lib/systemd/user.
# -Drfkill=enabled: unlike the other options, "auto" leaves it out (bluetooth and
# network modules use it to show the disabled state).
install meson ninja-build pkgconf scdoc wayland-protocols libwayland-dev \
    libgtkmm-3.0-dev libdbusmenu-gtk3-dev libgtk-layer-shell-dev libjsoncpp-dev \
    libspdlog-dev libfmt-dev libsigc++-2.0-dev libinput-dev libnl-3-dev \
    libnl-genl-3-dev libpulse-dev libudev-dev libupower-glib-dev libplayerctl-dev \
    libwireplumber-0.5-dev libpipewire-0.3-dev libxkbregistry-dev libxkbcommon-dev \
    libevdev-dev
waybar_tag="0.16.0"
git clone --depth 1 -b $waybar_tag https://github.com/Alexays/Waybar.git
cd Waybar
meson setup build --prefix=/usr/local --buildtype=release \
    -Dsystemd=disabled -Dtests=disabled -Dcava=disabled -Dmpd=disabled \
    -Djack=disabled -Dsndio=disabled -Dgps=disabled -Dwwan=disabled \
    -Drfkill=enabled
ninja -C build
sudo ninja -C build install
cd ..

# Start the /usr/local build from the apt package's waybar.service
mkdir -p ~/.config/systemd/user/waybar.service.d
cat >~/.config/systemd/user/waybar.service.d/local-build.conf <<'EOF'
# Written by installation_scripts/3_hyprland_for_ubuntu_26_04.sh: waybar is built
# from source into /usr/local, this unit comes from the apt package.
[Service]
ExecStart=
ExecStart=/usr/local/bin/waybar
EOF

cd ~

# Charger and battery notifications (power_monitor.sh), linked by place_dots.sh,
# and the waybar override above
systemctl --user daemon-reload
systemctl --user enable power-monitor.service

# Generate the wallust colour files (rofi, waybar, swaync, luciole) from the
# default wallpaper. awww-daemon (started by Hyprland) restores the wallpaper
# itself; it can't run here, outside of Hyprland.
wallust run -s "$SCRIPT_DIR/../assets/sddm-wallpaper.jpg"

echo ""
echo "Stage 3 done, reboot and log in to the \"Hyprland (uwsm)\" session."
