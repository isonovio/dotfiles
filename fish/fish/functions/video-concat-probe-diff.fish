function video-concat-probe-diff
    if test (count $argv) -ne 1
        echo "Usage: video_probe_concat_diff <folder>"
        return 1
    end

    set dir $argv[1]

    if not test -d "$dir"
        echo "Error: '$dir' is not a directory"
        return 1
    end

    # Collect files
    set files (ls "$dir"/*.mp4 2>/dev/null)

    if test (count $files) -lt 2
        echo "Need at least two .mp4 files"
        return 1
    end

    # Function to probe a file (video + audio)
    function _probe -a media_file
        ffprobe -v error \
            -show_entries \
            stream=index,codec_type,codec_name,profile,level,width,height,pix_fmt,r_frame_rate,avg_frame_rate,time_base,sample_rate,channels,channel_layout \
            -of json "$media_file"
    end

    # Baseline
    set baseline_file $files[1]
    set baseline (_probe "$baseline_file")

    for f in $files[2..-1]
        set current (_probe "$f")

        if test "$current" != "$baseline"
            echo "=== DIFFERENT: "(basename "$f")" ==="
            diff \
                (echo "$baseline" | psub) \
                (echo "$current"  | psub)
        end
    end

    functions --erase _probe
end
