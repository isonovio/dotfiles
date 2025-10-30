#!/usr/bin/env fish

set -l DOTFILE_PATH "$HOME/Files/apps/dotfiles"
set -l SYMLINKS_FILE_NAME "_symlinks.txt"

# Colors
set -l BLUE   (set_color blue)
set -l ORANGE (set_color ffaf00)
set -l GREEN  (set_color green)
set -l RESET  (set_color normal)

if not test -d "$DOTFILE_PATH"
    if test -e "$DOTFILE_PATH"
        echo "DOTFILE_PATH $ORANGE'$DOTFILE_PATH'$RESET is not a directory" >&2
    else
        echo "DOTFILE_PATH $ORANGE'$DOTFILE_PATH'$RESET does not exist" >&2
    end
    exit 1
end

for dir in $DOTFILE_PATH/*/
    set -l symlinks_file "$dir/$SYMLINKS_FILE_NAME"
    if not test -f "$symlinks_file"
        echo "$GREEN==> No $ORANGE'$SYMLINKS_FILE_NAME' file found in $ORANGE'$dir'$RESET$RESET" >&2
        continue
    end

    set -l dir_name (path basename "$dir")
    echo "$GREEN==> Processing $dir_name/$SYMLINKS_FILE_NAME$RESET"

    while read -l line
        set -l line (string trim -- $line)
        # Skip empty lines or lines starting with '#'
        if test -z "$line"; or string match -rq '^\s*#' -- $line
            continue
        end

        # Split into two fields: src and dest (limit to 2 parts, split on any whitespace)
        set parts (string split -m1 ' ' -- $line)
        set -l src  $parts[1]
        set -l dest $parts[2]

        # Expand things like ~ or $HOME (mirrors eval+echo behavior from bash)
        set -l srcpath  (eval echo -- $src)
        set -l destpath (eval echo -- $dest)
        set -l srcpath (path normalize "$dir/$srcpath")

        if test -e "$destpath"; or test -L "$destpath"
            echo "$BLUE$destpath$RESET already exists, removing and overwriting with $ORANGE$srcpath$RESET"
            rm -rf -- "$destpath"
        else
            echo "linking $ORANGE$src$RESET to $BLUE$dest$RESET"
        end
        ln -s "$srcpath" "$destpath"
    end < "$symlinks_file"
end
