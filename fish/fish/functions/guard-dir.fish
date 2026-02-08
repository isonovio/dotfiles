function guard-dir --argument-names dir
    set RED (set_color red)
    set NORMAL (set_color normal)

    test (count $argv) -eq 1; or begin
        echo $RED"[ERROR] usage: guard-dir <dir>"$NORMAL >&2
        return 1
    end

    test -d "$dir"; or begin
        echo $RED"[ERROR] '$dir' is not a directory."$NORMAL >&2
        return 1
    end

    return 0
end
