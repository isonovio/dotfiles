function aws-polly --argument-names voice text
    if test -z "$voice" || test -z "$text"
        echo "[ERROR] usage: aws-polly <voice> <text>" >&2
        return 1
    end

    set ts (date "+%Y%m%d%H%M%S")
    aws polly synthesize-speech \
        --engine standard \
        --voice-id $voice \
        --output-format mp3 \
        --text $text \
        "speech_$ts.mp3"
end
