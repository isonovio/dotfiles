function media-date-check \
    --description "check if date of media file matches filename"
    set RED (set_color red)
    set BLUE (set_color blue)
    set PURPLE (set_color purple) # skipped
    set GREEN (set_color green) # already correct
    set YELLOW (set_color yellow) # need to fix
    set NORMAL (set_color normal)

    # parse args
    set fix_mode false
    set folder ""
    for arg in $argv
        if test "$arg" = --fix
            set fix_mode true
        else if test -z "$folder"
            set folder $arg
        end
    end

    # guard: folder is provided
    test -z "$folder"; and begin
        echo "usage: media-date-check [--fix] <folder>"
        echo "    --fix   update date to match filename"
        return 1
    end

    # guard: folder exists
    test -d $folder; or begin
        echo $RED"[ERROR]: '$folder' is not a folder"$NORMAL
        return 1
    end

    # guard: exiftool is available
    type -q exiftool; or begin
        echo $RED"[ERROR]: exiftool is not installed"$NORMAL
        return 1
    end

    # counters
    set photo_exif_correct 0
    set photo_exif_wrong 0
    set photo_fs_correct 0
    set photo_fs_wrong 0
    set video_exif_correct 0
    set video_exif_wrong 0
    set video_fs_correct 0
    set video_fs_wrong 0
    set file_ignored 0

    # file extensions
    set photo_extensions jpg jpeg JPG JPEG png PNG heic HEIC gif GIF webp WEBP
    set video_extensions mp4 MP4 mov MOV m4v M4V webm WEBM

    echo $BLUE"[INFO] processing media files in: $folder"$NORMAL
    echo

    for file in $folder/*
        # guard: is file
        test -f $file; or continue

        set filename (basename $file)
        set target_date (string sub -l 10 $filename) # first 10 characters, expecting yyyy-mm-dd

        # guard: filename matches yyyy-mm-dd pattern
        string match -qr '^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$' $target_date; or begin
            echo $PURPLE"[IGNORED] $NORMAL$filename$PURPLE: invalid date in filename"$NORMAL
            set file_ignored (math $file_ignored + 1)
            continue
        end

        # get file extension
        set extension (string match -r '\.[^.]+$' $filename | string sub -s 2)

        if contains $extension $photo_extensions # is photo
            set file_datetime ""

            # get EXIF date
            for tag in DateTimeOriginal CreateDate
                set exif_datetime (exiftool -s -s -s -$tag -d "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
                test -z "$exif_datetime"; and continue
                test "$exif_datetime" = "0000-00-00 00:00:00"; and continue
                set file_datetime "$exif_datetime"
                break
            end
            test -n "$file_datetime"; and begin
                set file_date (string sub -l 10 $file_datetime)
                set file_time (string sub -s 12 $file_datetime)
                echo $file_date $target_date
                if test "$file_date" = "$target_date"
                    echo $GREEN"[CORRECT] $NORMAL$filename$GREEN: correct EXIF date, skipped"$NORMAL
                    set photo_exif_correct (math $photo_exif_correct + 1)
                else # fix EXIF date
                    set new_datetime "$target_date $file_time"
                    if $fix_mode
                        exiftool -overwrite_original \
                            -DateTimeOriginal="$new_datetime" \
                            -CreateDate="$new_datetime" \
                            -ModifyDate="$new_datetime" \
                            "$file" &>/dev/null
                        echo $YELLOW"[ FIXED ] $NORMAL$filename$YELLOW: wrong EXIF date $file_date, updated to $new_datetime"$NORMAL
                    else
                        echo $YELLOW"[ WRONG ] $NORMAL$filename$YELLOW: wrong EXIF date $file_date, would update to $new_datetime"$NORMAL
                    end
                    set photo_exif_wrong (math $photo_exif_wrong + 1)
                end
                continue
            end

            # get filesystem date
            set file_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
            test -n "$file_datetime"; and begin
                set file_date (string sub -l 10 $file_datetime)
                set file_time (string sub -s 12 $file_datetime)
                if test "$file_date" = "$target_date"
                    echo $GREEN"[CORRECT] $NORMAL$filename$GREEN: correct filesystem date, skipped"$NORMAL
                    set photo_fs_correct (math $photo_fs_correct + 1)
                else # fix filesystem date
                    set new_datetime "$target_date $file_time"
                    if $fix_mode
                        exiftool -overwrite_original \
                            -FileCreateDate="$new_datetime" \
                            -FileModifyDate="$new_datetime" \
                            "$file" &>/dev/null
                        echo $YELLOW"[ FIXED ] $NORMAL$filename$YELLOW: wrong filesystem date $file_date, updated to $new_datetime"$NORMAL
                    else
                        echo $YELLOW"[ WRONG ] $NORMAL$filename$YELLOW: wrong filesystem date $file_date, would update to $new_datetime"$NORMAL
                    end
                    set photo_fs_wrong (math $photo_fs_wrong + 1)
                end
                continue
            end

            echo $PURPLE"[IGNORED] $NORMAL$filename$PURPLE: no date metadata found, skipped"$NORMAL
            set file_ignored (math $file_ignored + 1)

        else if contains $extension $video_extensions # is video
            set file_datetime ""

            # get QuickTime date
            set file_datetime (exiftool -s -s -s -QuickTime:CreateDate -d "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
            test "$file_datetime" = "0000:00:00 00:00:00"; and set file_datetime ""
            test -n "$file_datetime"; and begin
                set file_date (string sub -l 10 $file_datetime)
                set file_time (string sub -s 12 $file_datetime)
                if test "$file_date" = "$target_date"
                    echo $GREEN"[CORRECT] $NORMAL$filename$GREEN: correct QuickTime date, skipped"$NORMAL
                    set video_exif_correct (math $video_exif_correct + 1)
                else # fix QuickTime date
                    set new_datetime "$target_date $qt_time"
                    if $fix_mode
                        exiftool -overwrite_original \
                            -QuickTime:CreateDate="$new_datetime" \
                            -QuickTime:ModifyDate="$new_datetime" \
                            -QuickTime:TrackCreateDate="$new_datetime" \
                            -QuickTime:TrackModifyDate="$new_datetime" \
                            -QuickTime:MediaCreateDate="$new_datetime" \
                            -QuickTime:MediaModifyDate="$new_datetime" \
                            "$file" &>/dev/null
                        echo $YELLOW"[ FIXED ] $NORMAL$filename$YELLOW: wrong QuickTime date $file_date, updated to $new_datetime"$NORMAL
                    else
                        echo $YELLOW"[ WRONG ] $NORMAL$filename$YELLOW: wrong QuickTime date $file_date, would update to $new_datetime"$NORMAL
                    end
                    set video_exif_wrong (math $video_exif_wrong + 1)
                end
                continue
            end

            # get filesystem date
            set file_datetime (stat -f "%SB" -t "%Y-%m-%d %H:%M:%S" "$file" 2>/dev/null)
            test -n "$file_datetime"; and begin
                set file_date (string sub -l 10 $file_datetime)
                set file_time (string sub -s 12 $file_datetime)
                if test "$file_date" = "$target_date"
                    echo $GREEN"[CORRECT] $NORMAL$filename$GREEN: correct filesystem date, skipped"$NORMAL
                    set video_fs_correct (math $video_fs_correct + 1)
                else # fix filesystem date
                    set new_datetime "$target_date $fs_time"
                    if $fix_mode
                        exiftool -overwrite_original \
                            -FileCreateDate="$new_datetime" \
                            -FileModifyDate="$new_datetime" \
                            "$file" &>/dev/null
                        echo $YELLOW"[ FIXED ] $NORMAL$filename$YELLOW: wrong filesystem date, updated to $new_datetime"$NORMAL
                    else
                        echo $YELLOW"[ WRONG ] $NORMAL$filename$YELLOW: wrong filesystem date, would update to $new_datetime"$NORMAL
                    end
                    set video_fs_wrong (math $video_fs_wrong + 1)
                end
                continue
            end

            echo $PURPLE"[IGNORED] $NORMAL$filename$PURPLE: no date metadata found, skipped"$NORMAL
            set file_ignored (math $file_ignored + 1)

        else # is neither photo nor video
            echo $PURPLE"[IGNORED] $NORMAL$filename$PURPLE: neither photo nor video: '$extension'"$NORMAL
            set file_ignored (math $file_ignored + 1)
            continue
        end
    end

    # summary
    set total_updated (math $photo_exif_wrong + $photo_fs_wrong + $video_exif_wrong + $video_fs_wrong)
    printf "\n"
    printf "======================= REPORT =======================\n"
    printf "            photos                  videos\n"
    printf "              exif  filesystem   quicktime  filesystem\n"
    printf "correct:       %3d         %3d         %3d         %3d\n" $photo_exif_correct $photo_fs_correct $video_exif_correct $video_fs_correct
    printf "wrong:         %3d         %3d         %3d         %3d\n" $photo_exif_wrong $photo_fs_wrong $video_exif_wrong $video_fs_wrong
    printf "\n"
    printf "ignored:       %3d\n" $file_ignored
    printf "updated:       %3d\n" $total_updated
end
