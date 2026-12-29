function twitch-backup \
    --argument-names src tgt \
    --description "Move a recorded Twitch stream and its chat off the server, then extract its audio and transcribe it"
    guard-binary rsync; or return 1
    guard-binary sha256sum; or return 1
    guard-binary ffmpeg; or return 1
    guard-binary trash; or return 1

    contains (count $argv) 1 2; or begin
        echo "usage: twitch-backup <src-stem> [tgt-stem]" >&2
        return 1
    end
    test -n "$tgt"; or set tgt $src

    set SERVER yn@do
    set READY_FOLDER /home/yn/apps/stream-recorder/data/ready
    set DOWNLOADS ~/Downloads
    set RECORDINGS ~/inbox/filen-upload
    set CHATS ~/twins/twitch-stream-chats
    set TRANSCRIPTS ~/twins/twitch-stream-transcripts
    set ENGLISH_AND_DUTCH "Hey guys, hoe is het? Nou, dat was echt een mooie ronde. One more match, then I'm done. Wie heeft er nog geld? Nice try, maakt niet uit."
    guard-dir $DOWNLOADS; or return 1
    guard-dir $RECORDINGS; or return 1
    guard-dir $CHATS; or return 1
    guard-dir $TRANSCRIPTS; or return 1

    set vod_remote "$READY_FOLDER/$src.ts"
    set vod_downloaded "$DOWNLOADS/$src.ts"
    set vod_remuxed "$DOWNLOADS/$tgt.mp4"
    set vod_final "$RECORDINGS/$tgt.mp4"
    set chat_remote "$READY_FOLDER/$src.jsonl"
    set chat_downloaded "$DOWNLOADS/$src.jsonl"
    set chat_final "$CHATS/$tgt.jsonl"
    set audio_extracted "$DOWNLOADS/$tgt.m4a"
    set audio_final "$RECORDINGS/$tgt.m4a"
    set transcript_written "$DOWNLOADS/$tgt.txt"
    set transcript_final "$TRANSCRIPTS/$tgt.txt"

    # Each round does one step, looking from the last step backward.
    # A file under its own name is complete.

    while not test -e "$vod_final"
        if test -e "$vod_remuxed"
            mv "$vod_remuxed" "$vod_final"
        else if test -e "$vod_downloaded"; and __twitch_gone_from_server $SERVER "$vod_remote"
            __twitch_remux "$vod_downloaded" "$vod_remuxed"
        else
            __twitch_move_from_server $SERVER "$vod_remote" "$vod_downloaded"
        end; or return 1
    end

    while not test -e "$chat_final"
        if test -e "$chat_downloaded"; and __twitch_gone_from_server $SERVER "$chat_remote"
            mv "$chat_downloaded" "$chat_final"
        else
            __twitch_move_from_server $SERVER "$chat_remote" "$chat_downloaded"
        end; or return 1
    end

    while not test -e "$audio_final"
        if test -e "$audio_extracted"
            mv "$audio_extracted" "$audio_final"
        else
            __twitch_extract_audio "$vod_final" "$audio_extracted"
        end; or return 1
    end

    while not test -e "$transcript_final"
        if test -e "$transcript_written"
            mv "$transcript_written" "$transcript_final"
        else
            __section "[INFO] transcribing $audio_final"
            media-transcribe --hint "$ENGLISH_AND_DUTCH" --output "$transcript_written" "$audio_final"
        end; or return 1
    end

    __section "[INFO] $tgt is backed up"
end

function __twitch_gone_from_server --argument-names server remote
    command ssh $server "test ! -e '$remote'"
end

function __twitch_move_from_server --argument-names server remote file
    set RED (set_color red)
    set NORMAL (set_color normal)
    set partial "$file.partial"

    if test -e "$file"
        mv "$file" "$partial"; or return 1
    end

    __section "[INFO] downloading $server:$remote"
    mktemp | read checksum_file
    command ssh -n $server "sha256sum '$remote'" >$checksum_file &
    set checksum_job $last_pid
    rsync -avP --append-verify "$server:$remote" "$partial"; or return 1

    __section "[INFO] comparing checksums"
    sha256sum "$partial" | string split --fields 1 ' ' | read actual
    wait $checksum_job
    string split --fields 1 ' ' <$checksum_file | read expected
    rm $checksum_file

    if test -z "$expected" -o "$expected" != "$actual"
        echo $RED"[ERROR] checksums differ, server: '$expected', here: '$actual'"$NORMAL >&2
        echo $RED"[ERROR] run again to retry; if they still differ, delete $partial first"$NORMAL >&2
        return 1
    end

    mv "$partial" "$file"
    and command ssh $server "rm '$remote'"
end

function __twitch_remux --argument-names input output
    set partial (path change-extension partial.mp4 "$output")

    __section "[INFO] remuxing $input"
    ffmpeg -y -fflags +genpts+igndts -i "$input" \
        -map 0:v -map 0:a -c copy -movflags +faststart \
        "$partial"
    and mv "$partial" "$output"
    and trash "$input"
end

function __twitch_extract_audio --argument-names input output
    set partial (path change-extension partial.m4a "$output")

    __section "[INFO] extracting the audio of $input"
    ffmpeg -y -i "$input" -vn -c:a copy "$partial"
    and mv "$partial" "$output"
end

function __section --argument-names title
    set_color blue
    string repeat -n $COLUMNS _
    echo "$title"
    string repeat -n $COLUMNS ‾
    set_color normal
end
