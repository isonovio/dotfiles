#!/usr/bin/env fish

function backup_header -a name
    set_color blue
    string repeat -n $COLUMNS _
    echo "BACKING UP $name PACKAGE LIST"
    string repeat -n $COLUMNS ‾
    set_color normal
end

function backup
    set -l BACKUP_PATH "$HOME/Files/apps/packages"

    backup_header homebrew
    set -l HOMEBREW_DIR "$BACKUP_PATH/homebrew"
    if test -d "$HOMEBREW_DIR"
        echo "Backing up to $HOMEBREW_DIR/Brewfile"
        brew bundle dump --file=$HOMEBREW_DIR/Brewfile --force
    else
        echo "Directory does not exist: $HOMEBREW_DIR"
    end

    backup_header cargo
    set -l CARGO_DIR "$BACKUP_PATH/cargo"
    if test -d "$CARGO_DIR"
        echo "Backing up to $CARGO_DIR/backup.json"
        cargo backup -o $CARGO_DIR/backup.json
    else
        echo "Directory does not exist: $CARGO_DIR"
    end

    backup_header pip
    set -l PIP_DIR "$BACKUP_PATH/pip"
    if test -d "$PIP_DIR"
        echo "Backing up to $PIP_DIR/frozen.txt"
        pip freeze > $PIP_DIR/frozen.txt
    else
        echo "Directory does not exist: $PIP_DIR"
    end
end
