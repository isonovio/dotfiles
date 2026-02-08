function media-date-copy --argument-names src dst
    guard-darwin; or return 1
    guard-binary exiftool; or return 1

    test (count $argv) -eq 2; or begin
        echo "usage: media-date-copy <source> <targer>"
        return 1
    end
    guard-file "$src"; or return 1
    guard-file "$dst"; or return 1

    set src_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$src")

    exiftool -overwrite_original \
        -FileCreateDate="$src_datetime" \
        -FileModifyDate="$src_datetime" \
        "$dst"
end
