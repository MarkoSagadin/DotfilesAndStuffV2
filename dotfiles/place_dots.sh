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

    echo "Creating new symlink: ${dest}"
    $asRoot ln -s "${dotfilesDir}/${2}" "${dest}"
}

# Create config folder if it does not exists, below symlinks fail otherwise
mkdir -p ~/.config

# Create symlink for a file/folder on a right in the folder on the left
linkDotfile /home/$USER .config/Thunar
linkDotfile /home/$USER .config/alacritty
linkDotfile /home/$USER .config/fontconfig
linkDotfile /home/$USER .config/gtk-3.0
linkDotfile /home/$USER .config/hypr
linkDotfile /home/$USER .config/icons
linkDotfile /home/$USER .config/nvim
linkDotfile /home/$USER .config/rofi
linkDotfile /home/$USER .config/swaync
linkDotfile /home/$USER .config/vale-styles
linkDotfile /home/$USER .config/wallust
linkDotfile /home/$USER .config/waybar
linkDotfile /home/$USER .config/wlsunset
linkDotfile /home/$USER .config/zathura
linkDotfile /home/$USER .config/zellij
linkDotfile /home/$USER .icons
linkDotfile /home/$USER .gitconfig
linkDotfile /home/$USER .prettierrc
linkDotfile /home/$USER .ssh
linkDotfile /home/$USER .tmux.conf
linkDotfile /home/$USER .vimrc
linkDotfile /home/$USER .zshrc
linkDotfile /home/$USER .vale.ini

linkDotfile /etc/udev/rules.d 99-charging_notification.rules
linkDotfile /etc/udev/rules.d 61-gpu-alias.rules

"${dotfilesDir}/setup_cron.sh"
