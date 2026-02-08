function video-overlap \
    --argument-names video1 video2 nframes \
    --description "Find overlapping frames between two videos."

    test -z "$video1" -o -z "$video2" -o -z "$nframes"; and begin
        echo "usage: video-overlap <video1> <video2> <nframes>"
        echo "    nframes: number of frames to check at the beginning of video2"
        return 1
    end
    # guard: video1 exists
    test -f $video1; or begin
        echo "[ERROR] video file '$video1' not found."
        return 1
    end
    # guard: video2 exists
    test -f $video2; or begin
        echo "[ERROR] video file '$video2' not found."
        return 1
    end
    # guard: nframes is an integer
    string match -qr '^[0-9]+$' $nframes; or begin
        echo "[ERROR] nframes '$nframes' is not an integer."
        return 1
    end
    set nframes_len (string length $nframes)

    # guard: ffmpeg is installed
    type -q ffmpeg; or begin
        echo "[ERROR] ffmpeg is not installed."
        return 1
    end

    set temp_dir (mktemp -d) # needs cleanup after function exits
    set v1_last $temp_dir/v1_last.png
    set v2_prefix $temp_dir/v2_

    echo "extracting the last frame from $video1..."
    ffmpeg -sseof -0.1 -i $video1 -update true $v1_last 2>/dev/null; or begin
        echo "Error: Failed to extract last frame from $video1"
        rm -rf $temp_dir
        return 1
    end

    echo "extracting the first $nframes frames from $video2..."
    ffmpeg -i $video2 -frames:v $nframes $v2_prefix"%0"$nframes_len"d.png" 2>/dev/null; or begin
        echo "Error: Failed to extract frames from $video2"
        rm -rf $temp_dir
        return 1
    end

    echo "comparing frames using SSIM..."
    set best_match_index 0
    set best_match_score 0
    set frame_index 0
    for frame in $v2_prefix*
        set frame_index (math $frame_index + 1)

        # use ffmpeg with SSIM filter to get similarity score (1.0 is perfect match)
        ffmpeg -i $v1_last -i $frame -lavfi ssim -f null - 2>&1 \
            | rg --only-matching 'All:[0-9.]+' \
            | sd 'All:' '' \
            | read score

        test -z "$score"; and begin
            echo "[ERROR] failed to extract SSIM score from frame $frame_index."
            continue
        end
        printf "    Frame %"$nframes_len"d: SSIM = %f\n" $frame_index $score

        test $score -gt $best_match_score; and begin
            set best_match_score $score
            set best_match_index $frame_index
        end

    end

    test $best_match_index -eq 0; and begin
        echo "[ERROR] no frames found"
        rm -rf $temp_dir
        return 1
    end

    set_color green
    echo "============================ BEST MATCH ============================"
    echo "Frame Index: $best_match_index (within the first $nframes frames)"
    echo "SSIM Score:  $best_match_score (1.0 is perfect match)"
    set_color normal

    rm -rf $temp_dir
    return 0
end
