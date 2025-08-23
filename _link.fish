#!/usr/bin/env fish

# Colors
set -l BLUE   (set_color blue)
set -l ORANGE (set_color ffaf00)   # 24‑bit “orange”-ish; tweak as you like
set -l RESET  (set_color normal)

# Read _symlinks.txt, skipping empty lines and comments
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

    if test -e "$destpath"; or test -L "$destpath"
        echo "$BLUE$dest$RESET already exists, removing and overwriting with $ORANGE$src$RESET"
        rm -rf -- "$destpath"
    else
        echo "linking $ORANGE$src$RESET to $BLUE$dest$RESET"
    end

    ln -s "$srcpath" "$destpath"
end < _symlinks.txt
