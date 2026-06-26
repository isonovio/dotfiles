function filen-bulk-rename --argument-names dir A B

    argparse exec -- $argv; or return 1

    if test -z "$dir" -o -z "$A" -o -z "$B"
        echo "Usage: filen-bulk-rename <dir> <search> <replace> [--exec]"
        return 1
    end

    set YELLOW (set_color YELLOW)
    set BLUE (set_color blue)
    set NORMAL (set_color normal)

    set files (string match "*$A*" (filen --skip-update ls "$dir" | string split --no-empty ' '))

    if test (count $files) -eq 0
        echo "[WARN] No files matching '$A' found in $dir"
        return 0
    end

    for name in $files
        set new_name (string replace -- "$A" "$B" "$name")
        if set -q _flag_exec
            echo "[INFO] Renaming: $YELLOW$name$NORMAL -> $BLUE$new_name$NORMAL"
            filen --skip-update mv "$dir/$name" "$dir/$new_name"
        else
            echo "[dry-run] Would rename: $YELLOW$name$NORMAL -> $BLUE$new_name$NORMAL"
        end
    end
end
