function guard-file --argument-names file
    set RED (set_color red)
    set NORMAL (set_color normal)

    test (count $argv) -eq 1; or begin
        echo $RED"[ERROR] usage: guard-file <file>"$NORMAL >&2
        return 1
    end

    test -f "$file"; or begin
        echo $RED"[ERROR] '$file' is not a file."$NORMAL >&2
        return 1
    end

    return 0
end
