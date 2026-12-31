function twitch-id --argument-names login --description "Print the numeric ID of a Twitch user"
    guard-binary curl; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: twitch-id <login>" >&2
        return 1
    end

    set API https://decapi.me/twitch/id
    set RED (set_color red)
    set NORMAL (set_color normal)

    curl --fail --silent --show-error "$API/$login" | string match --regex '^\d+$'; or begin
        echo $RED"[ERROR] no ID found for $login"$NORMAL >&2
        return 1
    end
end
