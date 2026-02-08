function nav \
    --argument-names base_dir \
    --description "fuzzy navigate to a subdirectory"
    guard-binary fd; or return 1
    guard-binary sk; or return 1
    guard-binary eza; or return 1

    # base_dir = if provided then argv[1] else cwd
    test -z "$base_dir"; and set base_dir .
    guard-dir "$base_dir"; or return 1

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
