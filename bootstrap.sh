#!/bin/sh
# usage: sh -c "$(curl -fsSL https://raw.githubusercontent.com/IsoNovio/dotfiles/main/bootstrap.sh)"
set -eu

REPO_URL="https://github.com/IsoNovio/dotfiles.git"
REPO_DIR="$HOME/Files/apps/dotfiles"
MISE_CONFIG_DIR_IN_REPO="mise/mise"

curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

mise bootstrap macos command-line-tools apply
mise bootstrap --from "$REPO_URL" --from-dir "$REPO_DIR" --config-dir "$MISE_CONFIG_DIR_IN_REPO"
