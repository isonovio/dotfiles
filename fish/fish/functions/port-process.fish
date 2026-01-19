function port-process --description "Find and optionally kill processes listening on a TCP port"
    # Parse arguments
    set -l kill_flag 0
    set -l port ""

    for arg in $argv
        switch $arg
            case --kill
                set kill_flag 1
            case '*'
                if test -z "$port"
                    set port $arg
                else
                    echo "Error: multiple ports specified"
                    echo "Usage: port-process [--kill] <port>"
                    return 1
                end
        end
    end

    if not string match -qr '^[0-9]+$' -- $port
        echo "Error: invalid port number $port"
        return 1
    end
    if test $port -lt 1 -o $port -gt 65535
        echo "Error: port must be between 1 and 65535"
        return 1
    end

    if test $kill_flag -eq 0
        lsof -iTCP:$port -sTCP:LISTEN
    else
        if not type -q lsof
            echo "Error: lsof is not available"
            return 1
        end
        set pids (lsof -t -iTCP:$port -sTCP:LISTEN 2>/dev/null)
        if test (count $pids) -eq 0
            echo "No LISTENing process found on TCP port $port."
            return 0
        end
        echo "Found process(es) on port $port:"
        for pid in $pids
            echo "  PID $pid: "(ps -p $pid -o pid=,user=,comm=,args=)
        end

        # Gracefully terminate
        for pid in $pids
            echo "Sending SIGTERM to PID $pid"
            sudo kill -TERM $pid 2>/dev/null
        end

        sleep 2

        # Force kill if still running
        for pid in $pids
            if kill -0 $pid 2>/dev/null
                echo "PID $pid still running; sending SIGKILL"
                sudo kill -KILL $pid 2>/dev/null
            else
                echo "PID $pid terminated."
            end
        end
    end
end
