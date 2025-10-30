function kill_process_on_port  --description "Find and kill processes listening on a TCP port"
    if test (count $argv) -ne 1
        echo "Usage: kill_process_on_port <port>"
        return 1
    end

    set port $argv[1]

    if not string match -qr '^[0-9]+$' -- $port
        echo "Error: port must be a number"
        return 1
    end
    if test $port -lt 1 -o $port -gt 65535
        echo "Error: port must be between 1 and 65535"
        return 1
    end

    # Find PIDs listening on the port (prefer lsof; fall back to ss/fuser)
    set pids
    if type -q lsof
        set pids (sudo lsof -tiTCP:$port -sTCP:LISTEN 2>/dev/null)
    else if type -q ss
        set pids (sudo ss -lptn "sport = :$port" 2>/dev/null | awk 'NR>1 {if (match($0, /pid=([0-9]+)/, a)) print a[1]}' | sort -u)
    else if type -q fuser
        set pids (sudo fuser -n tcp $port 2>/dev/null | tr ' ' '\n' | sort -u)
    else
        echo "Error: need lsof, ss, or fuser installed."
        return 1
    end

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
