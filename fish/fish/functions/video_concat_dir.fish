function video_concat_dir
    # Parse arguments
    set -l reenc false
    set -l dir ""

    for arg in $argv
        switch $arg
            case --reenc
                set reenc true
            case '*'
                set dir $arg
        end
    end

    # Check argument
    if test -z "$dir"
        echo "Usage: video_concat_dir [--reenc] <directory>"
        echo "  --reenc: Re-encode video (fixes timebase/sync issues)"
        return 1
    end

    # Ensure directory exists
    if not test -d $dir
        echo "Error: '$dir' is not a directory"
        return 1
    end

    # Get folder name (for output file)
    set folder_name (basename (realpath $dir))

    # Move into directory
    pushd $dir >/dev/null

    # Get sorted list of mp4 files
    set -l files (ls *.mp4 ^/dev/null | sort)

    if test (count $files) -eq 0
        echo "Error: No .mp4 files found in $dir"
        popd >/dev/null
        return 1
    end

    if test $reenc = true
        # Re-encode: use concat filter for perfect sync
        set -l inputs
        set -l filter_parts
        set -l idx 0
        set -l GOP 120

        for file in $files
            # Regenerate timestamps only if missing/broken
            set inputs $inputs \
                -fflags +genpts \
                -i "$file"

            # Reset PTS at clip boundary, preserve frame durations
            set filter_parts $filter_parts "
                [$idx:v]setpts=PTS-STARTPTS[v$idx];
                [$idx:a]asetpts=PTS-STARTPTS[a$idx];
            "

            set idx (math $idx + 1)
        end

        # Build concat input list
        set -l concat_inputs
        for i in (seq 0 (math $idx - 1))
            set concat_inputs $concat_inputs "[v$i][a$i]"
        end

        set -l concat_filter \
            (string join '' $filter_parts) \
            (string join '' $concat_inputs) \
            "concat=n=$idx:v=1:a=1[outv][outa]"

        ffmpeg \
            -y \
            -avoid_negative_ts make_zero \
            $inputs \
            -filter_complex "$concat_filter" \
            -map "[outv]" -map "[outa]" \
            -c:v libx264 \
            -pix_fmt yuv420p \
            -g $GOP \
            -movflags +faststart \
            -c:a aac \
            "$folder_name.mp4"

    else
        # Fast copy: use concat demuxer
        for file in $files
            echo "file '$file'"
        end >list.txt

        ffmpeg -f concat -safe 0 -i list.txt -c copy "$folder_name.mp4"
    end

    popd >/dev/null
end
