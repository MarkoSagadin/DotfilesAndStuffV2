#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro

#Common

install zsh eza git-absorb

# Install tmux plugin manager and install all plugins, this file should kept
# out of git.
if [ ! -d ~/.tmux/plugins/tpm ]; then
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi
bash ~/.tmux/plugins/tpm/scripts/install_plugins.sh

# zoxide (smarter cd), official installer: newer than the distro packages
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

# herdr, terminal workspace manager for coding agents (https://herdr.dev/tui/).
# The installer verifies the binary's checksum and puts it in ~/.local/bin.
curl -fsSL https://herdr.dev/install.sh | sh

# vim-herdr-navigation: Ctrl+h/j/k/l across Neovim splits and herdr panes.
# Its key bindings are in ~/.config/herdr/config.toml (linked by place_dots.sh),
# the Neovim side is in nvim's lua/plugins/essentials.lua. Needs jq.
install jq
rm -fr ~/.local/share/vim-herdr-navigation
git clone https://github.com/paulbkim-dev/vim-herdr-navigation.git ~/.local/share/vim-herdr-navigation
~/.local/bin/herdr plugin link ~/.local/share/vim-herdr-navigation

# Install various fonts
mkdir -p ~/.fonts

# Temporary build/download folder, removed when the script exits (also on errors)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.zip
unzip -o Meslo.zip -d ~/.fonts
rm -fr Meslo.zip

wget https://github.com/googlefonts/noto-emoji/raw/main/2D/fonts/NotoColorEmoji.ttf
mv NotoColorEmoji.ttf ~/.fonts

# Install SFMono font
git clone https://github.com/shaunsingh/SFMono-Nerd-Font-Ligaturized.git
cd SFMono-Nerd-Font-Ligaturized
mv *.otf ~/.fonts
cd ..
rm -fr SFMono-Nerd-Font-Ligaturized

git clone https://github.com/sahibjotsaggu/San-Francisco-Pro-Fonts.git
cd San-Francisco-Pro-Fonts
mv *.otf ~/.fonts
cd ..
rm -fr San-Francisco-Pro-Fonts

# Material design icons
git clone https://github.com/Templarian/MaterialDesign-Font.git
cd MaterialDesign-Font
cp *.ttf ~/.fonts
cd ..
rm -fr MaterialDesign-Font

# Update new fonts
fc-cache -fv

if [ "$DISTRO" = "MANJARO" ]; then
    # Manjaro specific
    install ghostty ripgrep fd clang tldr github-cli glab
    installyay diff-so-fancy
else
    # Ubuntu specific
    # Not related to development, but it makes life easier when learning new commands
    pipx install tldr

    sudo add-apt-repository ppa:aos1/diff-so-fancy -y
    sudo apt-get update
    install diff-so-fancy ripgrep fd-find gh glab

    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mkasberg/ghostty-ubuntu/HEAD/install.sh)"
fi

cd ~/

# Bye bye bash, hello zsh
chsh -s $(which zsh)

echo ""
echo "############################################################"
echo "Stage 1 was installed"
echo ""
echo "Logout and log back in for the shell changes to take affect,"
echo "or continue with the rest of the installation scripts."
echo "############################################################"
