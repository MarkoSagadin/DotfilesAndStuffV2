#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

# A fresh install has stale (or no) package lists
update

remove_snap=""
install_firefox_deb=""

if [ "$DISTRO" = "UBUNTU" ]; then
    ask_yes_no "Do you want to completly remove Snap?" remove_snap
    ask_yes_no "Do you want to install Firefox as a Debian package and not as Snap package?" install_firefox_deb

    if [ "$remove_snap" = "Y" ]; then
        "$SCRIPT_DIR/support_scripts/remove_snap.sh"
    fi

    if [ "$install_firefox_deb" = "Y" ]; then
        "$SCRIPT_DIR/support_scripts/install_firefox_deb.sh"
    fi
fi

# Downloads (go, llvm.sh) happen in a temporary folder, removed when the script
# exits (also on errors)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

#### Common section ####

# Basics
install curl \
    git \
    git-lfs \
    tmux \
    wl-clipboard \
    tree \
    make \
    gcc-multilib \
    gcc \
    unzip \
    bash \
    wget \
    openocd \
    gdb \
    minicom \
    picocom \
    python3 \
    bison \
    htop \
    ccache \
    dfu-util \
    zathura \
    gperf \
    file \
    fzf \
    flameshot \
    figlet \
    lolcat \
    vim

# AI coding CLIs, official installers (both update themselves)
# Claude Code: https://code.claude.com/docs/en/setup, installs ~/.local/bin/claude
curl -fsSL https://claude.ai/install.sh | bash
# Codex: https://github.com/openai/codex
# (non-interactive: otherwise it asks to start Codex in the middle of this script)
curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
# opencode: https://opencode.ai/docs, installs ~/.opencode/bin (PATH set in .zshrc,
# --no-modify-path: otherwise it appends to ~/.zshrc, which is in this repo)
curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path

# nvm (Node Version Manager): https://github.com/nvm-sh/nvm, installs ~/.nvm.
# PROFILE=/dev/null: .zshrc already loads it (lazily), don't let it edit .zshrc
PROFILE=/dev/null bash -c 'curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash'

#### System specific section ####
if [ "$DISTRO" = "MANJARO" ]; then
    # Manjaro Linux specific packages, some of them are named differently as on Ubuntu
    install base-devel \
        python-pip \
        ninja \
        python-setuptools \
        python-wheel \
        xz \
        zathura-djvu \
        zathura-pdf-mupdf \
        go \
        transmission-gtk \
        rust \
        lua \
        luarocks \
        nodejs \
        firefox \
        cmake \
        npm \
        fastfetch \
        imagemagick # needed by wallust to read wallpapers
else
    # Needed for latest cmake binary
    wget https://apt.kitware.com/kitware-archive.sh
    sudo bash kitware-archive.sh
    install software-properties-common \
        lsb-release \
        g++ \
        cmake \
        python3-pip \
        dconf-editor \
        dconf-cli \
        uuid-runtime \
        ninja-build \
        python3-setuptools \
        python3-wheel \
        python3-pip \
        pipx \
        xz-utils \
        lua5.4 \
        liblua5.4-dev \
        luarocks

    rm kitware-archive*

    # fastfetch from its PPA, newer than the Ubuntu package
    sudo add-apt-repository ppa:zhangsongcui3371/fastfetch -y
    install fastfetch

    pipx ensurepath

    # Install the latest golang, cause apt version is veeery old
    GO_VERSION=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -n1)
    wget "https://go.dev/dl/${GO_VERSION}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "${GO_VERSION}.linux-amd64.tar.gz"
    rm "${GO_VERSION}.linux-amd64.tar.gz"

    # Same here, current LTS, npm will also get installed
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    install nodejs

    # Ubuntu is a stable distro, bla bla bla
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

    # LLVM tooling, like clang-tidy, clang-format, clang-sa
    wget https://apt.llvm.org/llvm.sh
    chmod +x llvm.sh
    sudo ./llvm.sh all # Install all packages, latest stable version
    rm llvm.sh
fi

# Compressed swap in RAM
"$SCRIPT_DIR/support_scripts/setup_zram.sh"

echo ""
echo "##########################################"
echo "Stage 0 was installed"
echo "##########################################"
