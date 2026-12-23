function twitch-chat-download-all \
    --argument-names channel \
    --description "Download the chat of every past broadcast of a Twitch channel"
    guard-binary yt-dlp; or return 1
    guard-binary TwitchDownloaderCLI; or return 1
    guard-binary curl; or return 1
    guard-binary jq; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: twitch-chat-download-all <channel>" >&2
        return 1
    end

    set RED (set_color red)
    set BLUE (set_color blue)
    set NORMAL (set_color normal)
    set INTERRUPTED 130

    string lower -- $channel | read channel
    set videos (__twitch_finished_broadcasts $channel); or return 1
    count $videos | read total
    set failed

    for video in $videos
        count *--$channel--$video.json >/dev/null; and continue

        contains --index -- $video $videos | read index
        echo $BLUE"[$index/$total] $video"$NORMAL
        __twitch_chat_download $channel $video
        set exit_code $status
        test $exit_code -eq $INTERRUPTED; and return $INTERRUPTED
        test $exit_code -eq 0; or set --append failed $video
    end

    if set --query failed[1]
        echo $RED"[ERROR] "(count $failed)" of $total failed, run again to retry: $failed"$NORMAL >&2
        return 1
    end
    echo $BLUE"[INFO] $channel is up to date, chats: $total"$NORMAL
end

function __twitch_finished_broadcasts --argument-names channel
    set RED (set_color red)
    set BLUE (set_color blue)
    set NORMAL (set_color normal)

    set videos (yt-dlp --ignore-config --flat-playlist --print id \
        "https://www.twitch.tv/$channel/videos?filter=archives&sort=time" \
        | string trim --left --chars v)
    test $pipestatus[1] -eq 0; or return 1

    set --query videos[1]; or begin
        echo $RED"[ERROR] no past broadcasts found for $channel"$NORMAL >&2
        return 1
    end

    __twitch_video_status $videos[1] | read newest_status; or return 1
    if test $newest_status = RECORDING
        echo $BLUE"[INFO] skipping $videos[1], which is still live"$NORMAL >&2
        set --erase videos[1]
    end

    for video in $videos
        echo $video
    end
end

function __twitch_video_status --argument-names video
    set GQL_URL https://gql.twitch.tv/gql
    set PUBLIC_CLIENT_ID kimne78kx3ncx6brgo4mv6wki5h1ko

    curl --silent --show-error $GQL_URL \
        --header "Client-ID: $PUBLIC_CLIENT_ID" \
        --json "{\"query\": \"{ video(id: $video) { status } }\"}" \
        | jq --raw-output '.data.video.status // empty'
end

function __twitch_chat_download --argument-names channel video
    mktemp -d | read folder
    set partial "$folder/$video.json"

    TwitchDownloaderCLI chatdownload --id $video --output "$partial" --banner=false --log-level Status,Warning,Error
    and jq --raw-output '.video.created_at | fromdate | strflocaltime("%Y-%m-%d")' "$partial" | read day
    and mv "$partial" "$day--$channel--$video.json"
    set result $status

    rm -r "$folder"
    return $result
end
