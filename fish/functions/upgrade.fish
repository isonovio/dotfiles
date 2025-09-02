#!/usr/bin/env fish

function upgrade_header -a name
    set_color blue
    string repeat -n $COLUMNS _
    echo "UPDATING $name PACKAGES"
    string repeat -n $COLUMNS ‾
    set_color normal
end

function upgrade
    set -l BLUE (set_color blue)
    set -l RESET (set_color normal)
    set -l SEPARATOR (string repeat -n $COLUMNS _)

    upgrade_header homebrew
    brew update
    brew upgrade

    upgrade_header npm
    npm update -g

    upgrade_header rustup
    rustup update

    upgrade_header cargo
    cargo install-update -a

    upgrade_header pip
    pip-review --auto

    upgrade_header uv
    uv tool upgrade --all

    upgrade_header espanso
    espanso package update all
end
