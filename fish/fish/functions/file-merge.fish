function file-merge --argument-names src dst
    if not test -f "$src"; or not test -f "$dst"
        echo "usage: file-merge <src> <dst>" >&2
        return 2
    end

    set -l tmp (mktemp); or begin
        echo "[ERROR] could not create temporary file" >&2
        return 1
    end

    echo "=== $dst  (left: disk, right: repo) ==="
    sdiff -w (tput cols) -o "$tmp" "$dst" "$src"
    set -l sdiff_status $status

    if test $sdiff_status -gt 1
        echo "[ERROR] sdiff failed; aborted" >&2
        rm -f "$tmp"
        return 1
    end

    set -l rc 0
    for target in "$src" "$dst"
        if cp "$tmp" "$target"
            echo "synced: $target"
        else
            echo "[ERROR] failed to sync $target" >&2
            set rc 1
            break
        end
    end

    rm -f "$tmp"
    return $rc
end
