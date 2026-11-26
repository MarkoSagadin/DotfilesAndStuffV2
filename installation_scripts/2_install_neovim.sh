#!/usr/bin/env bash

set -euo pipefail

. ./helper_functions.sh
check_distro

# Common

# Neovim tooling - linters, formatters
cargo install tree-sitter-cli

if [ "$DISTRO" = "MANJARO" ]; then
    # Manjaro specific
    install neovim python-pynvim
else
    # Ubuntu specific
    install python3-pynvim

    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
    sudo rm -rf /opt/nvim-linux-x86_64
    sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
    rm nvim-linux-x86_64.tar.gz
fi

echo ""
echo "##########################################"
echo "Stage 2 was installed"
echo "##########################################"
