function guard-darwin
    set RED (set_color red)
    set NORMAL (set_color normal)

    test (uname) = Darwin; or begin
        echo $RED"[ERROR] the OS is not macOS"$NORMAL >&2
        return 1
    end

    return 0
end
