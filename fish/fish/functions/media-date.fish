function media-date -d "Get the date of media files from EXIF/metadata or filesystem"
    # Check if exiftool is available
    if not command -q exiftool
        set_color red
        echo "Error: exiftool is required. Install with: brew install exiftool" >&2
        set_color normal
        return 1
    end

    # Show usage if no arguments
    if test (count $argv) -eq 0
        echo "Usage: media_date FILE|DIR [FILE|DIR...]"
        echo "Get dates from media files (EXIF metadata or filesystem)"
        return 1
    end

    # Collect all files to process
    set -l files_to_process

    for item in $argv
        if test -f "$item"
            set -a files_to_process "$item"
        else if test -d "$item"
            # Find common media files in directory
            for ext in jpg jpeg png heic mp4 mov avi mkv m4v 3gp JPG JPEG PNG HEIC MP4 MOV
                for file in "$item"/**/*.$ext
                    test -f "$file"; and set -a files_to_process "$file"
                end
            end
        else
            set_color red
            echo "$item: Not found" >&2
            set_color normal
        end
    end

    if test (count $files_to_process) -eq 0
        set_color red
        echo "Error: No media files found" >&2
        set_color normal
        return 1
    end

    # Process each file
    for file in $files_to_process
        set -l date_found ""

        # Try EXIF/metadata first
        set -l exif_tags DateTimeOriginal CreateDate CreationDate MediaCreateDate TrackCreateDate
        for tag in $exif_tags
            set -l exif_date (exiftool -$tag -s -s -s "$file" 2>/dev/null)

            # Skip invalid dates like 0000:00:00
            if test -n "$exif_date"; and not string match -q "*0000:00:00*" "$exif_date"
                set date_found "$exif_date"
                set_color blue
                echo "$file: $date_found [metadata]"
                set_color normal
                break
            end
        end

        # Fall back to filesystem creation time
        if test -z "$date_found"
            set -l birth_time (stat -f %B "$file" 2>/dev/null)
            if test -n "$birth_time"
                set date_found (date -r "$birth_time" "+%Y:%m:%d %H:%M:%S")
                set_color yellow
                echo "$file: $date_found [filesystem]"
                set_color normal
            else
                set_color red
                echo "$file: No date found"
                set_color normal
            end
        end
    end
end
