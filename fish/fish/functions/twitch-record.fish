function twitch-record \
    --argument-names channel \
    --description "Continuously record every stream for a Twitch channel"

    if test -z "$channel"
        echo "Usage: twitch-record <channel>"
        return 1
    end

    set TWITCH_DL_PATH "$HOME/Files/inbox/nip-impact-media/twitch"
    if not test -d "$TWITCH_DL_PATH"
        echo (set_color red) "[ERROR] download dir '$TWITCH_DL_PATH' does not exist" (set_color normal)
        return 1
    end

    while true
        set datetime (date "+%Y-%m-%d_%H-%M-%S")
        set outfile "$TWITCH_DL_PATH/{$datetime}_{$channel}.mp4"

        echo (set_color blue) (date) "[INFO] waiting for $channel to go live..." (set_color normal)
        osascript -e "display notification \"waiting for $channel stream to go live\" with title \"Twitch Recorder\""

        streamlink \
            --twitch-disable-hosting \
            --retry-streams 30 \
            --retry-max 0 \
            --hls-live-restart \
            "https://www.twitch.tv/$channel" \
            best \
            -o "$outfile"

        set exit_code $status
        if test $exit_code -eq 130
            echo (set_color blue) (date) "[INFO] streamlink was interrupted by user" (set_color normal)
            break
        else if test $exit_code -ne 0
            echo (set_color red) (date) "[ERROR] streamlink exited with $exit_code; retrying in 15s"
            sleep 15
        else
            echo (set_color blue) (date) "[INFO] stream ended; saved to $outfile" (set_color normal)
            osascript -e "display notification \"$channel stream ended; saved to $outfile\" with title \"Twitch Recorder\""
            sleep 30
        end
    end
end
