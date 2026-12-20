#!/usr/bin/env bash

dotfilesDir=$(cd "$(dirname "$0")" && pwd)

function linkDotfile {
    dest="${1}/${2}"
    dateStr=$(date +%Y-%m-%d-%H%M)

    # Only use sudo for places outside of the home folder (like /etc), so that
    # links in home stay owned by the user.
    asRoot=""
    if [ ! -w "${1}" ]; then
        asRoot="sudo"
    fi

    if [ -h "${dest}" ]; then
        # Existing symlink
        echo "Removing existing symlink: ${dest}"
        $asRoot rm "${dest}"

    elif [ -e "${dest}" ]; then
        # Existing file or dir
        echo "Backing up existing file/dir: ${dest}"
        $asRoot mv "${dest}" "${dest}.${dateStr}"
    fi

    # Parent folders of single-file links (e.g. ~/.config/herdr) may not exist yet
    $asRoot mkdir -p "$(dirname "${dest}")"

    echo "Creating new symlink: ${dest}"
    $asRoot ln -s "${dotfilesDir}/${2}" "${dest}"
}

# Create config folder if it does not exists, below symlinks fail otherwise
mkdir -p ~/.config

# Create symlink for a file/folder on a right in the folder on the left
linkDotfile "$HOME" .config/ghostty
# Only config.toml: herdr keeps its own state (plugins, socket) in that folder
linkDotfile "$HOME" .config/herdr/config.toml
# Only settings.ini: GTK apps write bookmarks (and other state) into these folders.
# An older version of this script linked the whole gtk-3.0 folder, undo that.
if [ -h "$HOME/.config/gtk-3.0" ]; then
    rm "$HOME/.config/gtk-3.0"
fi
linkDotfile "$HOME" .config/gtk-3.0/settings.ini
linkDotfile "$HOME" .config/gtk-4.0/settings.ini
linkDotfile "$HOME" .config/hypr
linkDotfile "$HOME" .config/luciole
linkDotfile "$HOME" .config/nvim
linkDotfile "$HOME" .config/rofi
linkDotfile "$HOME" .config/swaync
linkDotfile "$HOME" .config/swayosd
linkDotfile "$HOME" .config/systemd/user/power-monitor.service
linkDotfile "$HOME" .config/uwsm
linkDotfile "$HOME" .config/vale-styles
linkDotfile "$HOME" .config/wallust
linkDotfile "$HOME" .config/waybar
linkDotfile "$HOME" .config/wlsunset
linkDotfile "$HOME" .config/zathura
linkDotfile "$HOME" .gitconfig
linkDotfile "$HOME" .prettierrc
linkDotfile "$HOME" .ssh/config
linkDotfile "$HOME" .tmux.conf
linkDotfile "$HOME" .vimrc
linkDotfile "$HOME" .zshrc
linkDotfile "$HOME" .vale.ini
