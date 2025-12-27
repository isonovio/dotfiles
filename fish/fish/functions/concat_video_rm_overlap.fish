function concat_video_rm_overlap -a video1 video2 overlap_frames output_file -d "Concatenate two videos, removing N overlapping frames from video2"
    # Check if all required arguments are provided
    if test (count $argv) -lt 4
        echo "Usage: concat_video_rm_overlap VIDEO1 VIDEO2 OVERLAP_FRAMES OUTPUT_FILE"
        echo "  VIDEO1: Path to the first video file"
        echo "  VIDEO2: Path to the second video file"
        echo "  OVERLAP_FRAMES: Number of frames to remove from the start of VIDEO2"
        echo "  OUTPUT_FILE: Path for the output concatenated video"
        return 1
    end

    # Check if input files exist
    if not test -f $video1
        echo "Error: Video file '$video1' not found"
        return 1
    end

    if not test -f $video2
        echo "Error: Video file '$video2' not found"
        return 1
    end

    # Check if overlap_frames is a valid number
    if not string match -qr '^[0-9]+$' $overlap_frames
        echo "Error: OVERLAP_FRAMES must be a positive integer"
        return 1
    end

    # Get the framerate of video2 to calculate the time offset
    set framerate (ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of default=noprint_wrappers=1:nokey=1 $video2)

    # Parse framerate (it's usually in format like "30/1" or "30000/1001")
    set fps_num (string split "/" $framerate)[1]
    set fps_den (string split "/" $framerate)[2]

    if test -z "$fps_den"
        set fps_den 1
    end

    # Calculate the time offset in seconds to skip
    set time_offset (math "$overlap_frames * $fps_den / $fps_num")

    echo "Concatenating videos..."
    echo "  Video 1: $video1"
    echo "  Video 2: $video2 (skipping first $overlap_frames frames = {$time_offset}s)"
    echo "  Output: $output_file"

    # Create trimmed video filename in working directory
    set video2_trimmed (path change-extension "" $video2)_trimmed(path extension $video2)

    # Trim the first N frames from video2
    echo "Step 1: Trimming overlap from second video..."
    ffmpeg -i $video2 -ss $time_offset $video2_trimmed

    # Concatenate the videos using concat filter (proper re-encoding)
    echo "Step 2: Concatenating videos..."
    ffmpeg -i $video1 -i $video2_trimmed -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[outv][outa]" -map "[outv]" -map "[outa]" $output_file

    echo ""
    echo "Intermediate file created:"
    echo "  - $video2_trimmed (trimmed second video)"
    echo "You can delete this file manually if no longer needed."

    if test -f $output_file
        echo "Success! Output saved to: $output_file"
        return 0
    else
        echo "Error: Failed to create output video"
        return 1
    end
end
