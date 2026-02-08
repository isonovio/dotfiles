function nav --argument-names base_dir --description "fuzzy navigate to a subdirectory"
    # base_dir = if provided then argv[1] else cwd
    test -z "$base_dir"; and set base_dir .
    test -d "$base_dir"; or begin
        echo "[ERROR] not a directory: $base_dir" >&2
        return 1
    end

    set orig_dir (pwd)
    cd $base_dir
    # use fuzzy find to find a subdirectory to cd into
    fd --type directory \
        | sk \
        --prompt "nav> " \
        --preview "eza {} --long --time-style long-iso --no-permissions --no-user" \
        | read target_dir

    # if nothing is chosen, return to original directory
    test -n "$target_dir"; and cd $target_dir; or cd $orig_dir
end
