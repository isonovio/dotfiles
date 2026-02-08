function media-date \
    --argument-names input_file \
    --description "get the date of media files from EXIF metadata or filesystem"
    set RED (set_color red)
    set BLUE (set_color blue)
    set YELLOW (set_color yellow)
    set NORMAL (set_color normal)

    # guard: exiftool is available
    type -q exiftool; or begin
        echo $RED"[ERROR] exiftool is not available."$NORMAL >&2
        return 1
    end

    # guard: at least one argument
    test -z "$input_file"; and begin
        echo "usage: media-date <input_file>" >&2
        return 1
    end

    set date_found ""

    # try EXIF/metadata first
    set exif_tags DateTimeOriginal CreateDate CreationDate MediaCreateDate TrackCreateDate
    for tag in $exif_tags
        set exif_date (exiftool -s -s -s -$tag -d "%Y-%m-%d %H:%M:%S" "$input_file" 2>/dev/null)

        # guard: date exists and is valid
        test -z "$exif_date"; and continue
        test "$exif_date" = "0000-00-00 00:00:00"; and continue

        set date_found "$exif_date"
        echo $BLUE"$input_file: $date_found [metadata]"$NORMAL >&2
        echo $date_found
        return
    end

    # then try filesystem date
    set birth_time (stat -f %B "$input_file" 2>/dev/null)
    test -n "$birth_time"; and begin
        set date_found (date -r "$birth_time" "+%Y-%m-%d %H:%M:%S")
        echo $YELLOW"$input_file: $date_found [filesystem]"$NORMAL >&2
        echo $date_found
        return
    end

    echo $RED"$input_file: NO DATE FOUND"$NORMAL >&2
    return 1
end
