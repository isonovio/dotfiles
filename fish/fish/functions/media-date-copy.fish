function media-date-copy
    if test (count $argv) -ne 2
        echo "Usage: media_copy_date SOURCE_FILE TARGET_FILE"
        return 1
    end

    set src $argv[1]
    set dst $argv[2]

    set -l src_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$src")

    exiftool -overwrite_original \
        -FileCreateDate="$src_datetime" \
        -FileModifyDate="$src_datetime" \
        "$dst"
end
