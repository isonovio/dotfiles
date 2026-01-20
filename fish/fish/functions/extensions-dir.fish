# PERFECTED

function extensions-dir --argument-names target_dir
    # use the provided argument or default to current directory
    if test -z "$target_dir"
        set target_dir .
    end

    # check if the directory exists
    if not test -d "$target_dir"
        echo "Error: Directory '$target_dir' does not exist" >&2
        return 1
    end

    # find all files with at least one dot
    # extract extensions
    # sort and remove duplicates
    # remove empty lines
    fd --type file '\.' "$target_dir" | sd '.*\\.' '' | sort -u | rg --invert-match '^$'
end
