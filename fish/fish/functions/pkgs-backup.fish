function pkgs-backup
    set BACKUP_PATH "$HOME/Files/apps/pkgs"
    if not test -d "$BACKUP_PATH"
        echo (set_color red)"[ERROR] backup dir '$BACKUP_PATH' does not exist."(set_color normal)
        return 1
    end

    set pkgs \
        homebrew "brew bundle dump --file=%s/Brewfile --force" \
        cargo "cargo backup -o %s/backup.json" \
        pip "pip freeze >%s/frozen.txt"

    for i in (seq 1 2 (count $pkgs))
        set name $pkgs[$i]
        set cmd $pkgs[(math $i + 1)]
        set backup_dir (path normalize "$BACKUP_PATH/$name")

        set_color blue
        string repeat -n $COLUMNS _
        echo "BACKING UP $name PACKAGE LIST TO $backup_dir"
        string repeat -n $COLUMNS ‾
        set_color normal

        eval (printf $cmd $backup_dir)
    end
end
