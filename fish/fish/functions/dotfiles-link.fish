function dotfiles-link
    set RED (set_color red) # error
    set YELLOW (set_color yellow) # warn
    set BLUE (set_color blue) # info
    set MAGENTA (set_color magenta) # src
    set GREEN (set_color green) # dest
    set NORMAL (set_color normal)

    set DOTFILES_PATH "$HOME/Files/apps/dotfiles"
    test -d "$DOTFILES_PATH"; or begin
        echo $RED"[ERROR] dotfiles dir $NORMAL$DOTFILES_PATH$RED does not exist."$NORMAL
        exit 1
    end

    set SYMLINKSFILE_NAME "_symlinks.txt"

    for dir in $DOTFILES_PATH/*/
        echo

        set symlinks_file "$dir/$SYMLINKSFILE_NAME"
        test -f "$symlinks_file"; or begin
            echo $YELLOW"[WARN] no $NORMAL$SYMLINKSFILE_NAME$YELLOW file found in $NORMAL$dir$YELLOW."$NORMAL
            continue
        end

        set dir_name (path basename "$dir")
        echo $BLUE"[INFO] processing $NORMAL$dir_name/$SYMLINKSFILE_NAME$BLUE."$NORMAL

        cat "$symlinks_file" | while read -l line
            # skip empty lines
            # skip lines starting with '#'
            set line (string trim -- $line)
            if test -z "$line"; or string match -rq '^\s*#' -- $line
                continue
            end

            # split into two fields: src and dest
            # expand things like ~ or $HOME
            # normalize path
            set parts (string split -m1 ' ' -- $line)
            set src $parts[1]
            set srcpath (eval echo -- $src)
            set srcpath (path normalize "$dir/$srcpath")
            set dest $parts[2]
            set destpath (eval echo -- $dest)

            if test -e "$destpath" -o -L "$destpath"
                echo "==> using $MAGENTA$src$NORMAL to overwrite $GREEN$dest$NORMAL."
                rm -rf -- "$destpath"
            else
                echo "==> linking $MAGENTA$src$NORMAL to $GREEN$dest$NORMAL."
            end
            ln -s "$srcpath" "$destpath"
        end
    end
end
