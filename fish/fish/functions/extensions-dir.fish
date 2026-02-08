function extensions-dir --argument-names target_dir
    guard-binary fd; or return 1
    guard-binary sd; or return 1
    guard-binary rg; or return 1

    # use the provided argument or default to current directory
    test "$target_dir"; or set target_dir .

    # check if the directory exists
    test -d "$target_dir"; or begin
        echo "[ERROR] '$target_dir' is not a directory" >&2
        return 1
    end

    # find all files with at least one dot
    # extract extensions
    # sort and remove duplicates
    # remove empty lines
    fd --type file '\.' "$target_dir" | sd '.*\\.' '' | sort -u | rg --invert-match '^$'
end
