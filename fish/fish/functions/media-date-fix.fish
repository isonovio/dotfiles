function media-date-fix --description "Update EXIF creation date for media files based on filename (yyyy-mm-dd)"
    # Check if exiftool is installed
    if not command -v exiftool >/dev/null 2>&1
        echo "Error: exiftool is not installed. Install it with: brew install exiftool"
        return 1
    end

    # Parse arguments
    set -l execute_mode false
    set -l folder ""

    for arg in $argv
        if test "$arg" = --execute
            set execute_mode true
        else if test -z "$folder"
            set folder $arg
        end
    end

    # Check if folder argument is provided
    if test -z "$folder"
        echo "Usage: update_media_date [--execute] <folder>"
        echo ""
        echo "Updates EXIF creation dates for media files that start with yyyy-mm-dd"
        echo "The date in the filename will be used while preserving the existing time."
        echo ""
        echo "Options:"
        echo "  --execute    Execute changes (default is dry-run mode)"
        return 1
    end

    # Check if folder exists
    if not test -d $folder
        echo "Error: Folder '$folder' does not exist"
        return 1
    end

    # Counters
    set -l photo_exif_correct 0
    set -l photo_exif_wrong 0
    set -l photo_filedate_correct 0
    set -l photo_filedate_wrong 0
    set -l video_exif_correct 0
    set -l video_exif_wrong 0
    set -l video_filedate_correct 0
    set -l video_filedate_wrong 0
    set -l skipped_other 0

    # File extensions
    set -l photo_extensions jpg jpeg JPG JPEG png PNG heic HEIC gif GIF webp WEBP
    set -l video_extensions mp4 MP4 mov MOV m4v M4V webm WEBM

    echo "Processing media files in: $folder"
    if test "$execute_mode" = false
        echo "(DRY RUN MODE - no changes will be made. Use --execute to apply changes)"
    else
        echo "(EXECUTE MODE - changes will be applied)"
    end
    echo ""

    # Loop over all files
    for file in $folder/*
        # Check if file exists and is a regular file
        if not test -f $file
            continue
        end

        set -l filename (basename $file)

        # Check if filename matches yyyy-mm-dd pattern
        if not string match -qr '^\d{4}-\d{2}-\d{2}' $filename
            continue
        end

        # Extract and validate date from filename
        set -l target_date (string sub -l 10 $filename)
        if not string match -qr '^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$' $target_date
            set_color purple
            echo "⚠️  $filename: invalid date in filename, skipped"
            set_color normal
            set skipped_other (math $skipped_other + 1)
            continue
        end

        # Get file extension
        set -l extension (string match -r '\.[^.]+$' $filename | string sub -s 2)

        # Determine file type
        set -l is_photo false
        set -l is_video false

        for ext in $photo_extensions
            if test "$extension" = "$ext"
                set is_photo true
                break
            end
        end

        if test "$is_photo" = false
            for ext in $video_extensions
                if test "$extension" = "$ext"
                    set is_video true
                    break
                end
            end
        end

        # Skip if neither photo nor video
        if test "$is_photo" = false; and test "$is_video" = false
            set_color purple
            echo "⊘ $filename: neither photo nor video, skipped"
            set_color normal
            set skipped_other (math $skipped_other + 1)
            continue
        end

        # Process based on file type
        if test "$is_photo" = true
            # Get EXIF date
            set -l exif_datetime (exiftool -s -s -s -DateTimeOriginal -d "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
            if test -z "$exif_datetime"
                set exif_datetime (exiftool -s -s -s -CreateDate -d "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
            end

            # Check if EXIF date is valid
            set -l has_valid_exif false
            if test -n "$exif_datetime"; and test "$exif_datetime" != "0000:00:00 00:00:00"
                set has_valid_exif true
                set -l exif_date (string sub -l 10 $exif_datetime)
                set -l exif_time (string sub -s 12 $exif_datetime)

                # Check if EXIF date is correct
                if test "$exif_date" = "$target_date"
                    set_color blue
                    echo "○ $filename: correct EXIF date, skipped"
                    set_color normal
                    set photo_exif_correct (math $photo_exif_correct + 1)
                else
                    # Update EXIF with target date and existing time
                    set -l new_datetime "$target_date $exif_time"
                    if test "$execute_mode" = true
                        exiftool -overwrite_original \
                            -DateTimeOriginal="$new_datetime" \
                            -CreateDate="$new_datetime" \
                            -ModifyDate="$new_datetime" \
                            "$file" >/dev/null 2>&1
                        set_color yellow
                        echo "✓ $filename: wrong EXIF date, updated to $new_datetime"
                        set_color normal
                    else
                        set_color yellow
                        echo "⊙ $filename: wrong EXIF date, would update to $new_datetime"
                        set_color normal
                    end
                    set photo_exif_wrong (math $photo_exif_wrong + 1)
                end
            end

            # If no valid EXIF, check file system date
            if test "$has_valid_exif" = false
                set -l fs_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
                if test -n "$fs_datetime"
                    set -l fs_date (string sub -l 10 $fs_datetime)
                    set -l fs_time (string sub -s 12 $fs_datetime)

                    # Check if file system date is correct
                    if test "$fs_date" = "$target_date"
                        set_color blue
                        echo "○ $filename: correct file system date, skipped"
                        set_color normal
                        set photo_filedate_correct (math $photo_filedate_correct + 1)
                    else
                        # Update file system metadata with target date and existing time
                        set -l new_datetime "$target_date $fs_time"
                        if test "$execute_mode" = true
                            exiftool -overwrite_original \
                                -FileCreateDate="$new_datetime" \
                                -FileModifyDate="$new_datetime" \
                                "$file" >/dev/null 2>&1
                            set_color yellow
                            echo "✓ $filename: wrong file system date, updated to $new_datetime"
                            set_color normal
                        else
                            set_color yellow
                            echo "⊙ $filename: wrong file system date, would update to $new_datetime"
                            set_color normal
                        end
                        set photo_filedate_wrong (math $photo_filedate_wrong + 1)
                    end
                else
                    set_color purple
                    echo "⚠️  $filename: no date metadata found, skipped"
                    set_color normal
                    set skipped_other (math $skipped_other + 1)
                end
            end

        else if test "$is_video" = true
            # Get QuickTime date
            set -l qt_datetime (exiftool -s -s -s -CreateDate -d "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)

            # Check if QuickTime date is valid
            set -l has_valid_qt false
            if test -n "$qt_datetime"; and test "$qt_datetime" != "0000:00:00 00:00:00"
                set has_valid_qt true
                set -l qt_date (string sub -l 10 $qt_datetime)
                set -l qt_time (string sub -s 12 $qt_datetime)

                # Check if QuickTime date is correct
                if test "$qt_date" = "$target_date"
                    set_color blue
                    echo "○ $filename: correct QuickTime date, skipped"
                    set_color normal
                    set video_exif_correct (math $video_exif_correct + 1)
                else
                    # Update QuickTime with target date and existing time
                    set -l new_datetime "$target_date $qt_time"
                    if test "$execute_mode" = true
                        exiftool -overwrite_original \
                            -QuickTime:CreateDate="$new_datetime" \
                            -QuickTime:ModifyDate="$new_datetime" \
                            -QuickTime:TrackCreateDate="$new_datetime" \
                            -QuickTime:TrackModifyDate="$new_datetime" \
                            -QuickTime:MediaCreateDate="$new_datetime" \
                            -QuickTime:MediaModifyDate="$new_datetime" \
                            "$file" >/dev/null 2>&1
                        set_color yellow
                        echo "✓ $filename: wrong QuickTime date, updated to $new_datetime"
                        set_color normal
                    else
                        set_color yellow
                        echo "⊙ $filename: wrong QuickTime date, would update to $new_datetime"
                        set_color normal
                    end
                    set video_exif_wrong (math $video_exif_wrong + 1)
                end
            end

            # If no valid QuickTime, check file system date
            if test "$has_valid_qt" = false
                set -l fs_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
                if test -n "$fs_datetime"
                    set -l fs_date (string sub -l 10 $fs_datetime)
                    set -l fs_time (string sub -s 12 $fs_datetime)

                    # Check if file system date is correct
                    if test "$fs_date" = "$target_date"
                        set_color blue
                        echo "○ $filename: correct file system date, skipped"
                        set_color normal
                        set video_filedate_correct (math $video_filedate_correct + 1)
                    else
                        # Update file system metadata with target date and existing time
                        set -l new_datetime "$target_date $fs_time"
                        if test "$execute_mode" = true
                            exiftool -overwrite_original \
                                -FileCreateDate="$new_datetime" \
                                -FileModifyDate="$new_datetime" \
                                "$file" >/dev/null 2>&1
                            set_color yellow
                            echo "✓ $filename: wrong file system date, updated to $new_datetime"
                            set_color normal
                        else
                            set_color yellow
                            echo "⊙ $filename: wrong file system date, would update to $new_datetime"
                            set_color normal
                        end
                        set video_filedate_wrong (math $video_filedate_wrong + 1)
                    end
                else
                    set_color purple
                    echo "⚠️  $filename: no date metadata found, skipped"
                    set_color normal
                    set skipped_other (math $skipped_other + 1)
                end
            end
        end
    end

    # Summary
    echo ""
    echo "=========================================="
    echo SUMMARY
    echo "=========================================="
    echo ""
    echo "Photos:"
    echo "  ✓ Correct EXIF date:          $photo_exif_correct"
    echo "  ✎ Wrong EXIF date:            $photo_exif_wrong"
    echo "  ✓ Correct file system date:   $photo_filedate_correct"
    echo "  ✎ Wrong file system date:     $photo_filedate_wrong"
    echo ""
    echo "Videos:"
    echo "  ✓ Correct QuickTime date:     $video_exif_correct"
    echo "  ✎ Wrong QuickTime date:       $video_exif_wrong"
    echo "  ✓ Correct file system date:   $video_filedate_correct"
    echo "  ✎ Wrong file system date:     $video_filedate_wrong"
    echo ""
    echo "Skipped (other):                $skipped_other"
    echo ""
    set -l total_updated (math $photo_exif_wrong + $photo_filedate_wrong + $video_exif_wrong + $video_filedate_wrong)
    echo "Total files updated:            $total_updated"
end
