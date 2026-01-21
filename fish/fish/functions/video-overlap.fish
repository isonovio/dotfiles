# PERFECTED

function video-overlap --argument-names video1 video2 nframes --description "Find overlapping frames between two videos."
    if test -z "$video1" -o -z "$video2" -o -z "$nframes"
        echo "Usage: find_video_overlap <video1> <video2> <nframes>"
        echo "    nframes: number of frames to check at the beginning of video2"
        return 1
    end

    # guard: video1 exists
    if not test -f $video1
        echo "Error: Video file '$video1' not found"
        return 1
    end

    # guard: video2 exists
    if not test -f $video2
        echo "Error: Video file '$video2' not found"
        return 1
    end

    # guard: nframes is an integer
    if not string match -qr '^[0-9]+$' $nframes
        echo "Error: nframes '$nframes' is not an integer"
        return 1
    end
    set nframes_len (string length $nframes)

    # guard: ffmpeg is installed
    if not command -q ffmpeg
        echo "Error: ffmpeg is required but not installed"
        return 1
    end

    set temp_dir (mktemp -d) # needs cleanup after function exits
    set v1_last $temp_dir/v1_last.png
    set v2_prefix $temp_dir/v2_

    echo "Extracting the last frame from $video1..."
    ffmpeg -sseof -0.1 -i $video1 -update true $v1_last 2>/dev/null; or begin
        echo "Error: Failed to extract last frame from $video1"
        rm -rf $temp_dir
        return 1
    end

    echo "Extracting the first $nframes frames from $video2..."
    ffmpeg -i $video2 -frames:v $nframes $v2_prefix"%0"$nframes_len"d.png" 2>/dev/null; or begin
        echo "Error: Failed to extract frames from $video2"
        rm -rf $temp_dir
        return 1
    end

    echo "Comparing frames using SSIM..."
    set best_match_index 0
    set best_match_score 0
    set frame_index 0
    for frame in $v2_prefix*
        set frame_index (math $frame_index + 1)

        # Use ffmpeg with SSIM filter to get similarity score (1.0 is perfect match)
        ffmpeg -i $v1_last -i $frame -lavfi ssim -f null - 2>&1 \
            | rg --only-matching 'All:[0-9.]+' \
            | sd 'All:' '' \
            | read score

        if test -z "$score"
            echo "Error: Failed to extract SSIM score from frame $frame_index."
            continue
        end
        printf "    Frame %"$nframes_len"d: SSIM = %f\n" $frame_index $score

        if test $score -gt $best_match_score
            set best_match_score $score
            set best_match_index $frame_index
        end

    end

    if test $best_match_index -eq 0
        echo "Error: No frames found"
        rm -rf $temp_dir
        return 1
    end

    set_color green
    echo ""
    echo "====================BEST MATCH===================="
    echo "Frame Index: $best_match_index (within the first $nframes frames)"
    echo "SSIM Score:  $best_match_score (1.0 is perfect match)"
    echo "=================================================="
    echo ""
    set_color normal

    rm -rf $temp_dir
    return 0
end
