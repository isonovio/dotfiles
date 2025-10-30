#!/usr/bin/env fish

function restore_header -a name
    set_color blue
    string repeat -n $COLUMNS _
    echo "RESTORING $name PACKAGES"
    string repeat -n $COLUMNS ‾
    set_color normal
end

function restore
    set -l BACKUP_PATH "$HOME/Files/apps/packages"

    restore_header homebrew
    set -l HOMEBREW_PATH "$BACKUP_PATH/homebrew/Brewfile"
    if test -f "$HOMEBREW_PATH"
        echo "Restoring from $HOMEBREW_PATH"
        brew bundle --file=$HOMEBREW_PATH
    else
        echo "File does not exist: $HOMEBREW_PATH"
    end

    restore_header fnm
    fnm install --latest

    restore_header cargo
    set -l CARGO_PATH "$BACKUP_PATH/cargo/backup.json"
    if test -f "$CARGO_PATH"
        echo "Restoring from $CARGO_PATH"
        cargo restore -b $CARGO_PATH
    else
        echo "File does not exist: $CARGO_PATH"
    end

    restore_header pip
    set -l PIP_PATH "$BACKUP_PATH/pip/frozen.txt"
    if test -f "$PIP_PATH"
        echo "Restoring from $PIP_PATH"
        pip install -r $PIP_PATH
    else
        echo "File does not exist: $PIP_PATH"
    end
end
