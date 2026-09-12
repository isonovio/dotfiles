function app-open --argument-names app
    guard-darwin; or return 1

    if test -z "$app"
        echo "[ERROR] usage: app-front <app>" >&2
        return 1
    end

    open -a "$app"
    osascript -e "tell application \"$app\" to activate"
end
