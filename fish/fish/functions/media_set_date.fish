function media_copy_date
    if test (count $argv) -ne 2
        echo "Usage: media_copy_date FILE DATETIME"
        return 1
    end

    set file $argv[1]
    set datetime $argv[2]

    exiftool -overwrite_original \
        -FileCreateDate="$datetime" \
        -FileModifyDate="$datetime" \
        "$file"
end
