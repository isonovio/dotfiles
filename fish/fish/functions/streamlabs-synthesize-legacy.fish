function streamlabs-synthesize-legacy --argument-names lang text
    if test -z "$text"
        echo "[ERROR] text must not be empty" >&2
        return 1
    end

    set valid_langs af-za am-et ar-xa bg-bg bn-in ca-es cmn-cn cmn-tw cs-cz da-dk de-de el-gr \
        en-au en-gb en-in en-us es-es es-us et-ee eu-es fi-fi fil-ph fr-ca fr-fr gl-es gu-in he-il \
        hi-in hr-hr hu-hu id-id is-is it-it ja-jp kn-in ko-kr lt-lt lv-lv ml-in mr-in ms-my nb-no \
        nl-be nl-nl pa-in pl-pl pt-br pt-pt ro-ro ru-ru sk-sk sr-rs sv-se ta-in te-in th-th tr-tr \
        uk-ua ur-in vi-vn yue-hk sq-al bs-ba km-kh la si-lk su-id sw cy-gb

    if not contains -- $lang $valid_langs
        echo "[ERROR]: '$lang' is not a supported language" >&2
        return 1
    end

    set encoded_text (string escape --style=url $text)
    set ts (date "+%Y%m%d%H%M%S")
    curl -L "https://streamlabs.com/tts/google/speak?text=$encoded_text&language=$lang" -o "synthesized_$ts.mp3"
end
