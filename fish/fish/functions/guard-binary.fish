function guard-binary --argument-names binary
    set RED (set_color red)
    set NORMAL (set_color normal)

    test (count $argv) -eq 1; or begin
        echo $RED"[ERROR] usage: guard-binary <binary>"$NORMAL >&2
        return 1
    end

    type -q "$binary"; or begin
        echo $RED"[ERROR] '$binary' is not available."$NORMAL >&2
        return 1
    end

    return 0
end
