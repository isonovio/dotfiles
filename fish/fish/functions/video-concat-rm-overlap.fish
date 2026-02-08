function video-concat-rm-overlap \
    --argument-names video1 video2 overlap_frames output_file \
    --description "concatenate two videos, removing N overlapping frames from video2"

    test -z "$video1" -o -z "$video2" -o -z "$overlap_frames" -o -z "$output_file"; and begin
        echo "usage: video-concat-rm-overlap <video1> <video2> <overlap_frames> <output_file>"
        echo "    video1:         path to the first video file"
        echo "    video2:         path to the second video file"
        echo "    overlap_frames: number of frames to remove from the start of video2"
        echo "    output_file:    path for the output concatenated video"
        return 1
    end
    test -f $video1; or begin
        echo "[ERROR] video file '$video1' not found"
        return 1
    end
    test -f $video2; or begin
        echo "[ERROR] video file '$video2' not found"
        return 1
    end
    string match -qr '^[1-9][0-9]*$' $overlap_frames; or begin
        echo "[ERROR] '$overlap_frames' must be a positive integer"
        return 1
    end

    # get the framerate of video2 to calculate the time offset
    set framerate (ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of default=noprint_wrappers=1:nokey=1 $video2)
    # parse framerate (it's usually in format like "30/1" or "30000/1001")
    set fps_num (string split "/" $framerate)[1]
    set fps_den (string split "/" $framerate)[2]
    test -z "$fps_den"; and set fps_den 1
    # calculate the time offset in seconds to skip
    set time_offset (math "$overlap_frames * $fps_den / $fps_num")

    echo "concatenating videos..."
    echo "    video1: $video1"
    echo "    video2: $video2 (skipping first $overlap_frames frames = {$time_offset}s)"
    echo "    output: $output_file"

    echo "trimming overlap from video2..."
    set video2_trimmed (path change-extension "" $video2)_trimmed(path extension $video2)
    ffmpeg -i $video2 -ss $time_offset $video2_trimmed

    echo "concatenating videos..."
    ffmpeg -i $video1 -i $video2_trimmed -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[outv][outa]" -map "[outv]" -map "[outa]" $output_file
    test -f $output_file; or begin
        echo "[ERROR] failed to create output video '$output_file'"
        return 1
    end

    echo "output saved to: $output_file"
end
