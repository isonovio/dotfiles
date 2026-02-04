function nav --description "Fuzzy navigate to a subdirectory"
    # base_dir = if provided then argv[1] else cwd
    set --local orig_dir (pwd)
    set --local base_dir (count $argv >/dev/null; and echo $argv[1]; or echo .)

    # if base_dir is not dir, exit 1
    if not test -d "$base_dir"
        echo "nav: not a directory: $base_dir" >&2
        return 1
    end

    # use fuzzy find to find a subdirectory to cd to
    cd $base_dir
    fd --type directory \
        | sk \
        --prompt "nav> " \
        --preview "eza {} --long --time-style long-iso --no-permissions --no-user" \
        | read --local target_dir

    # if nothing is chosen, return to original directory
    test -n "$target_dir"; and cd $target_dir; or cd $orig_dir
end
