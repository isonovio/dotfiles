function media-date-set --argument-names file datetime
    guard-binary exiftool; or return 1

    test (count $argv) -eq 2; or begin
        echo "usage: media-date-set <file> <datetime>"
        return 1
    end
    guard-file "$file"; or return 1

    exiftool -overwrite_original \
        -FileCreateDate="$datetime" \
        -FileModifyDate="$datetime" \
        "$file"
end
