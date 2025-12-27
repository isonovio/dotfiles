function find_video_overlap --description "Find overlapping frames between two videos"
    # Usage: find_video_overlap VIDEO1 VIDEO2 N
    # Finds the best matching frame in the first N frames of VIDEO2 that matches the last frame of VIDEO1

    if test (count $argv) -lt 3
        echo "Usage: find_video_overlap VIDEO1 VIDEO2 N"
        echo "  VIDEO1: First video file"
        echo "  VIDEO2: Second video file"
        echo "  N: Number of frames to check in VIDEO2"
        return 1
    end

    set video1 $argv[1]
    set video2 $argv[2]
    set n_frames $argv[3]

    # Validate input files
    if not test -f $video1
        echo "Error: Video file '$video1' not found"
        return 1
    end

    if not test -f $video2
        echo "Error: Video file '$video2' not found"
        return 1
    end

    # Check for required tools
    if not command -q ffmpeg
        echo "Error: ffmpeg is required but not installed"
        return 1
    end

    # Create temporary directory
    set temp_dir (mktemp -d)

    # Ensure cleanup on exit
    function cleanup_temp
        rm -rf $temp_dir
    end
    trap cleanup_temp EXIT

    echo "Extracting last frame from $video1..."
    # Extract the last frame from video1
    ffmpeg -sseof -1 -i $video1 -update 1 -q:v 1 $temp_dir/last_frame.png -y 2>/dev/null

    if test $status -ne 0
        echo "Error: Failed to extract last frame from $video1"
        cleanup_temp
        return 1
    end

    echo "Extracting first $n_frames frames from $video2..."
    # Extract first N frames from video2
    ffmpeg -i $video2 -vf "select=lt(n\,$n_frames)" -vsync 0 -q:v 1 $temp_dir/frame_%04d.png -y 2>/dev/null

    if test $status -ne 0
        echo "Error: Failed to extract frames from $video2"
        cleanup_temp
        return 1
    end

    echo "Comparing frames using SSIM..."
    set best_match_index 0
    set best_match_score 0
    set frame_index 1

    # Compare each frame with the last frame of video1 using ffmpeg's SSIM filter
    for frame in $temp_dir/frame_*.png
        if not test -f $frame
            continue
        end

        # Use ffmpeg with SSIM filter to get similarity score (1.0 is perfect match)
        set ssim_output (ffmpeg -i $temp_dir/last_frame.png -i $frame -lavfi ssim -f null - 2>&1 | grep "All:")

        # Extract SSIM score (format: "All:0.XXXXX")
        set score (echo $ssim_output | string match -r 'All:([0-9.]+)' | string replace 'All:' '')

        if test -n "$score"
            echo "  Frame $frame_index: SSIM = $score"

            # Check if this is the best match so far (higher is better for SSIM)
            set is_better (awk -v s="$score" -v b="$best_match_score" 'BEGIN { print (s > b) ? 1 : 0 }')
            if test "$is_better" -eq 1
                set best_match_score $score
                set best_match_index $frame_index
            end
        end

        set frame_index (math $frame_index + 1)
    end

    # Clean up
    cleanup_temp

    if test $best_match_index -eq 0
        echo "Error: No matching frames found"
        return 1
    end

    echo ""
    echo "============================================"
    echo "Best match found at frame $best_match_index of $video2"
    echo "SSIM score: $best_match_score (1.0 is perfect match)"
    echo "============================================"
    echo ""
    echo "This suggests that frame $best_match_index of $video2 matches the end of $video1"
    echo "You can trim $video2 starting from frame $best_match_index to remove the overlap"

    # Return the frame number for scripting purposes
    echo $best_match_index

    return 0
end
