function video_framerate
    if test (count $argv) -ne 1
        echo "Usage: video_framerate <video_file>"
        return 1
    end

    set -l file $argv[1]

    if not test -f "$file"
        echo "Error: file not found: $file"
        return 1
    end

    # Duration (seconds)
    set -l duration (ffprobe -v error \
        -show_entries format=duration \
        -of default=nw=1:nk=1 \
        "$file")

    if test -z "$duration"
        echo "Error: could not read duration"
        return 1
    end

    # Average frame rate (fraction)
    set -l fps_frac (ffprobe -v error \
        -select_streams v:0 \
        -show_entries stream=avg_frame_rate \
        -of default=nw=1:nk=1 \
        "$file")

    # Convert FPS fraction to float
    set -l fps (math "$fps_frac")

    # Count keyframes (quick scan)
    set -l keyframes (ffprobe -v error \
        -select_streams v:0 \
        -skip_frame nokey \
        -show_frames \
        -show_entries frame=key_frame \
        "$file" | grep -c key_frame=1)

    # Keyframes per second
    set -l kf_per_sec (math "$keyframes / $duration")

    # Estimated GOP size (frames)
    set -l gop (math "$fps / $kf_per_sec")

    # Output
    echo "File:            $file"
    echo "Duration:        $duration s"
    echo "Frame rate:      $fps fps ($fps_frac)"
    echo "Keyframes/sec:   $kf_per_sec fps ($keyframes keyframes)"
    echo "Estimated GOP:   $gop frames"
end
