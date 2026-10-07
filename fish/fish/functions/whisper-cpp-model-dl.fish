function whisper-cpp-model-dl --argument-names model app
    if test -z "$model"
        echo "[ERROR] usage: whisper-cpp-model-dl <model>" >&2
        return 1
    end

    switch "$app"
        case ''
            set prefix "ggerganov/whisper.cpp"
        case vad
            set prefix ggml-org/whisper-vad
        case '*'
            echo "[ERROR] unknown app: $app" >&2
            return 1
    end

    curl -fL --retry 3 -C - \
        -o "ggml-$model.bin" \
        "https://huggingface.co/$prefix/resolve/main/ggml-$model.bin"
end

# EXAMPLES
# whisper-cpp-model-dl large-v3
# whisper-cpp-model-dl ggml-silero-v6.2.0 vad
