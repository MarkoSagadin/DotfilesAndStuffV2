#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro

# Temporary build/download folder, removed when the script exits (also on errors)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

if [ "$DISTRO" = "MANJARO" ]; then
    installyay spotify slack-desktop otii nrfutil nrfconnect-appimage

else
    # Ubuntu specific
    # spotify
    # If this dir is not present then spotify can't be run from rofi, only from terminal.
    sudo mkdir -p /usr/share/desktop-directories/

    curl -sS https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc | sudo gpg --dearmor --yes -o /etc/apt/trusted.gpg.d/spotify.gpg
    echo "deb https://repository.spotify.com stable non-free" | sudo tee /etc/apt/sources.list.d/spotify.list
    sudo apt-get update
    install spotify-client
fi

echo ""
echo "##########################################"
echo "Stage 4 was installed"
echo "##########################################"
