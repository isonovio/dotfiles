function video-clip
    argparse r/reenc -- $argv
    or return 1

    if test (count $argv) -ne 3
        echo "Usage: video-clip [--reenc] <input> <start-time> <end-time>"
        return 1
    end

    set input $argv[1]
    set start $argv[2]
    set end $argv[3]

    # Base name without extension
    set base (basename "$input")
    set name (string replace -r '\.[^.]*$' '' "$base")

    # Sanitize times for filename (replace : with -)
    set start_fs (string replace -a ':' '.' "$start")
    set end_fs (string replace -a ':' '.' "$end")

    set output $name"_"$start_fs"-"$end_fs".mp4"

    if set -q _flag_reenc
        ffmpeg -i "$input" -ss "$start" -to "$end" \
            -c:v libx264 -c:a aac \
            "$output"
    else
        ffmpeg -i "$input" -ss "$start" -to "$end" \
            -c copy \
            "$output"
    end
end
