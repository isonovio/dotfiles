function file-exist --argument-names src dst --description "Check if all files in <src> exist in <dst>"
    guard-dir "$src"; or return 1
    guard-dir "$dst"; or return 1
    guard-binary fd; or return 1
    guard-darwin; or return 1

    for file in (fd --type f --hidden . "$src")
        set name (basename "$file")
        set size (stat -f%z "$file")

        set found 0

        for candidate in (fd --type f --hidden --glob "$name" "$dst")
            if test (stat -f%z "$candidate") = "$size"
                set found 1
                break
            end
        end

        if test "$found" = 0
            echo "MISSING: $file  ($size bytes)"
        end
    end
end
