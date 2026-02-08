function diff-dir \
    --argument-names dir1 dir2 \
    --description "Compare two directory trees side-by-side, showing only differences"
    guard-binary tree; or return 1
    guard-binary delta; or return 1

    test (count $argv) -eq 2; or begin
        echo "Usage: diff_dir <dir1> <dir2>"
        return 1
    end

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

    # --noreport omits the summary line
    # psub saves the output into a temporary file and feed the file
    delta --side-by-side \
        (tree --noreport --sort name $dir1 | psub) \
        (tree --noreport --sort name $dir2 | psub)
end
