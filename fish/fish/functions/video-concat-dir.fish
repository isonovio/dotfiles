function video-concat-dir
    argparse r/reenc -- $argv
    or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: video-concat-dir [-r|--reenc] <dir>"
        return 1
    end
    set dir $argv[1]
    test -d $dir; or begin
        echo "[ERROR] '$dir' is not a directory"
        return 1
    end

    set folder_name (basename (realpath $dir))
    pushd $dir >/dev/null

    set files (ls *.mp4 ^/dev/null | sort)
    test (count $files) -eq 0; and begin
        echo "Error: No .mp4 files found in $dir"
        popd >/dev/null
        return 1
    end

    if set -q _flag_reenc # re-encode: use concat filter for perfect sync
        set inputs
        set filter_parts
        set idx 0
        set GOP 120

        for file in $files
            # regenerate timestamps only if missing/broken
            set inputs $inputs -fflags +genpts -i "$file"
            # reset PTS at clip boundary, preserve frame durations
            set filter_parts $filter_parts \
                "[$idx:v]setpts=PTS-STARTPTS[v$idx];[$idx:a]asetpts=PTS-STARTPTS[a$idx];"
            set idx (math $idx + 1)
        end

        # build concat input list
        set concat_inputs
        for i in (seq 0 (math $idx - 1))
            set concat_inputs $concat_inputs "[v$i][a$i]"
        end

        set concat_filter \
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

    else # fast copy: use concat demuxer
        for file in $files
            echo "file '$file'"
        end >list.txt

        ffmpeg -f concat -safe 0 -i list.txt -c copy "$folder_name.mp4"
    end

    popd >/dev/null
end
