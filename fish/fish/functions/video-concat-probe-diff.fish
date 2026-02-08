function video-concat-probe-diff --argument-names dir
    guard-binary ffprobe; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: video-concat-probe-diff <dir>"
        return 1
    end
    guard-dir "$dir"; or return 1

    set files (ls "$dir"/*.mp4 2>/dev/null)
    test (count $files) -lt 2; and begin
        echo "[ERROR] need at least two .mp4 files"
        return 1
    end

    set baseline ""
    set baseline_file ""
    for file in $files
        set current (ffprobe \
            -v error -show_entries \
            stream=index,codec_type,codec_name,profile,level,width,height,pix_fmt,r_frame_rate,avg_frame_rate,time_base,sample_rate,channels,channel_layout \
            -of json "$file")

        test -z "$baseline"; and begin
            set baseline $current
            set baseline_file $file
            continue
        end

        test "$current" = "$baseline"; or begin
            echo "=== DIFFERENT: "(basename $baseline_file)" vs "(basename $file)" ==="
            diff (echo "$baseline" | psub) (echo "$current"  | psub)
        end
    end

end
