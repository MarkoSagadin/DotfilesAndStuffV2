#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro

# Common

# Neovim tooling - linters, formatters
# rustup (stage 0) puts cargo in ~/.cargo/bin, which isn't on the PATH of an
# already open terminal. Manjaro's rust package has no such file.
if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
fi
cargo install tree-sitter-cli

if [ "$DISTRO" = "MANJARO" ]; then
    # Manjaro specific
    install neovim
else
    # Ubuntu specific
    # Latest release in /opt, linked into /usr/local/bin so every shell, sudo and
    # desktop launcher finds it (before any distro nvim in /usr/bin)
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
    sudo rm -rf /opt/nvim-linux-x86_64
    sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
    rm nvim-linux-x86_64.tar.gz
    sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
fi

echo ""
echo "##########################################"
echo "Stage 2 was installed"
echo "##########################################"
