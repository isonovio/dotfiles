function diff_dir --description "Compare two directory trees side-by-side, showing only differences"
    if test (count $argv) -ne 2
        echo "Usage: diff_dir DIR1 DIR2"
        return 1
    end

    set -l dir1 $argv[1]
    set -l dir2 $argv[2]

    test -d $dir1; or begin
        echo "Error: '$dir1' is not a directory"
        return 1
    end
    test -d $dir2; or begin
        echo "Error: '$dir2' is not a directory"
        return 1
    end

    type -q tree; or begin
        echo "Error: 'tree' command not found"
        return 127
    end
    type -q diff; or begin
        echo "Error: 'diff' command not found"
        return 127
    end

    # --noreport omits the summary line so diff focuses on structure
    diff -y --suppress-common-lines \
        (tree --noreport -- $dir1 | psub) \
        (tree --noreport -- $dir2 | psub)
end
