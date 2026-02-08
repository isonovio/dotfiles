function pkgs-restore
    guard-binary brew; or return 1
    guard-binary cargo; or return 1
    guard-binary pip; or return 1

    set BACKUP_PATH "$HOME/Files/apps/pkgs"
    test -d "$BACKUP_PATH"; or begin
        echo (set_color red)"[ERROR] backup dir '$BACKUP_PATH' does not exist."(set_color normal) >&2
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

        test -f "$backup_file"; or begin
            echo (set_color red)"[ERROR] backup file '$backup_file' does not exist."(set_color normal) >&2
            continue
        end

        eval (printf $cmd $backup_file)
    end
end
