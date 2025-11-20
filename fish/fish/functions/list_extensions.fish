function list_extensions
    # use the provided argument or default to current directory
    set -l target_dir $argv[1]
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
    find "$target_dir" -type f -name '*.*' | sed -n 's/.*\.//p' | sort -u | grep -v '^$'
end
