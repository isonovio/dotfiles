function video-clip
    guard-binary ffmpeg; or return 1

    argparse r/reenc -- $argv; or return 1
    test (count $argv) -eq 3; or begin
        echo "usage: video-clip [--reenc] <input> <start-time> <end-time>"
        return 1
    end
    set input $argv[1]
    set start $argv[2]
    set end $argv[3]

    # remove folder
    set base (basename "$input")
    # remove extension
    set name (string replace -r '\.[^.]*$' '' "$base")
    # sanitize times for filename (replace : with -)
    set start_fs (string replace -a ':' '.' "$start")
    set end_fs (string replace -a ':' '.' "$end")
    # get output file name
    set output $name"_"$start_fs"-"$end_fs".mp4"

    if set -q _flag_reenc
        ffmpeg -i "$input" -ss "$start" -to "$end" -c:v libx264 -preset slow -c:a copy "$output"
    else
        ffmpeg -i "$input" -ss "$start" -to "$end" -c copy "$output"
    end
end
