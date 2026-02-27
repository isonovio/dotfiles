function __capture_cmd --on-event fish_preexec
    set -g __last_cmd $argv[1]
end

function notify
    guard-darwin; or return 1

    set _status $status
    osascript -e "display notification \"exit status: $_status\" with title \"$__last_cmd\""

    return $_status
end
