# PERFECTED

function pkgs-backup
    function backup-one -a name backup_fn
        set BACKUP_PATH "$HOME/Files/apps/packages"

        set_color blue
        string repeat -n $COLUMNS _
        echo "BACKING UP $name PACKAGE LIST"
        string repeat -n $COLUMNS ‾
        set_color normal

        set backup_dir (path normalize "$BACKUP_PATH/$name")
        mkdir -p $backup_dir
        echo "Backing up to $backup_dir"
        $backup_fn $backup_dir
    end

    function backup-homebrew -a backup_dir
        brew bundle dump --file=$backup_dir/Brewfile --force
    end

    function backup-cargo -a backup_dir
        cargo backup -o $backup_dir/backup.json
    end

    function backup-pip -a backup_dir
        pip freeze >$backup_dir/frozen.txt
    end

    backup-one homebrew backup-homebrew
    backup-one cargo backup-cargo
    backup-one pip backup-pip
end
