function video-transcribe --argument-names input
    if test -z "$input"
        echo "[ERROR] usage: video-transcribe <video-or-audio>" >&2
        return 1
    end

    set model ~/Inbox/models/ggml-large-v3.bin
    if not test -f "$model"
        echo "[ERROR] model $model does not exist" >&2
        return 1
    end

    set stem (path change-extension '' "$input")
    set tmp (mktemp -d)
    set wav $tmp/audio.wav

    ffmpeg -i "$input" -ac 1 -ar 16000 -c:a pcm_s16le "$wav"
    and whisper-cli -m "$model" -f "$wav" -l en -t 8 -mc 0 -et 2.8 -np >"$stem.txt"
    set result $status

    rm -r "$tmp"
    return $result
end
