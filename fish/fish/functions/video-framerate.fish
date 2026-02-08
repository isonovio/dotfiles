function video-framerate --argument-names file
    guard-binary ffmpeg; or return 1
    guard-binary ffprobe; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: video-framerate <video_file>"
        return 1
    end
    guard-file "$file"; or return 1

    # get duration in seconds
    set duration (ffprobe -v error \
        -show_entries format=duration \
        -of default=nw=1:nk=1 \
        "$file")
    test -z "$duration"; and begin
        echo "[ERROR] could not read video duration"
        return 1
    end

    # average frame rate in fraction
    set fps_frac (ffprobe -v error \
        -select_streams v:0 \
        -show_entries stream=avg_frame_rate \
        -of default=nw=1:nk=1 \
        "$file")
    # frac to float
    set fps (math "$fps_frac")

    # count keyframes with quick scan
    set keyframes (ffprobe -v error \
        -select_streams v:0 \
        -skip_frame nokey \
        -show_frames \
        -show_entries frame=key_frame \
        "$file" | grep -c key_frame=1)
    # keyframes per second
    set kf_per_sec (math "$keyframes / $duration")

    # estimate GOP size in frames
    set gop (math "$fps / $kf_per_sec")

    # result
    echo "File:            $file"
    echo "Duration:        $duration s"
    echo "Frame rate:      $fps fps ($fps_frac)"
    echo "Keyframes/sec:   $kf_per_sec fps ($keyframes keyframes)"
    echo "Estimated GOP:   $gop frames"
end
