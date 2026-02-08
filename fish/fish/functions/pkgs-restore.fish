function pkgs-restore
    set BACKUP_PATH "$HOME/Files/apps/pkgs"
    if not test -d "$BACKUP_PATH"
        echo (set_color red)"[ERROR] backup dir '$BACKUP_PATH' does not exist."(set_color normal)
        return 1
    end

    set pkgs \
        homebrew Brewfile "brew bundle --file=%s" \
        cargo backup.json "cargo restore --backup %s" \
        pip frozen.txt "pip install --requirement %s"

    for i in (seq 1 3 (count $pkgs))
        set name $pkgs[$i]
        set file $pkgs[(math $i + 1)]
        set cmd $pkgs[(math $i + 2)]
        set backup_file (path normalize "$BACKUP_PATH/$name/$file")

        set_color blue
        string repeat -n $COLUMNS _
        echo "RESTORING $name PACKAGES FROM $backup_file"
        string repeat -n $COLUMNS ‾
        set_color normal

        if not test -f "$backup_file"
            echo (set_color red)"[ERROR] backup file '$backup_file' does not exist."(set_color normal)
            continue
        end

        eval (printf $cmd $backup_file)
    end
end
