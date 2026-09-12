if test (uname) = Darwin
    function __capture_cmd --on-event fish_preexec
        set -g __last_cmd $argv[1]
    end

    function notify
        set -l exit_status $status
        set -l message "Exit status: $exit_status"
        set -l title (test -n "$__last_cmd"; and echo "$__last_cmd"; or echo "Command finished")

        osascript \
            -e 'on run argv' \
            -e 'display notification (item 2 of argv) with title (item 1 of argv)' \
            -e 'end run' \
            -- "$title" "$message" >/dev/null 2>&1

        return $exit_status
    end
end
