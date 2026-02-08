function media-date-copy --argument-names src dst
    test -z "$src" -o -z "$dst"; and begin
        echo "usage: media-date-copy <source> <targer>"
        return 1
    end

    set src_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$src")

    exiftool -overwrite_original \
        -FileCreateDate="$src_datetime" \
        -FileModifyDate="$src_datetime" \
        "$dst"
end
