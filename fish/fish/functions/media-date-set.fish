function media-date-set --argument-names file datetime
    test -z "$file" -o -z "$datetime"; and begin
        echo "usage: media-date-set <file> <datetime>"
        return 1
    end

    exiftool -overwrite_original \
        -FileCreateDate="$datetime" \
        -FileModifyDate="$datetime" \
        "$file"
end
