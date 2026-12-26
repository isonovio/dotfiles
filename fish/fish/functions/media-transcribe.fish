function media-transcribe
    argparse 'hint=' 'output=' -- $argv; or return 1
    test (count $argv) -eq 1; or begin
        echo "[ERROR] usage: media-transcribe [--hint <sample-of-the-speech>] [--output <file>] <video-or-audio>" >&2
        return 1
    end
    set input $argv[1]

    set model ~/files/apps/whisper-cpp/models/ggml-large-v3.bin
    if not test -f "$model"
        echo "[ERROR] model $model does not exist" >&2
        return 1
    end

    set output (path change-extension txt "$input")
    set --query _flag_output; and set output "$_flag_output"

    # `-mc 42` leaves room for a hint of 41 tokens only
    set context -mc 0
    set --query _flag_hint; and set context -mc 42 --carry-initial-prompt --prompt "$_flag_hint"

    set tmp (mktemp -d)
    set wav $tmp/audio.wav
    set partial $tmp/transcript.txt

    ffmpeg -i "$input" -ac 1 -ar 16000 -c:a pcm_s16le "$wav"
    and whisper-cli -m "$model" -f "$wav" -l en -t 8 $context -et 2.8 -np >"$partial"
    and mv "$partial" "$output"
    set result $status

    rm -r "$tmp"
    return $result
end
