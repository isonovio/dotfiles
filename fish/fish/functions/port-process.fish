function port-process --description "Find and optionally kill processes listening on a TCP port"
    argparse k/kill -- $argv; or return 1
    test (count $argv) -eq 1; or begin
        echo "usage: port-process [--kill] <port>"
        return 1
    end
    set port $argv[1]

    # guard: valid port number
    string match -qr '^[0-9]+$' $port; or begin
        echo "[ERROR] invalid port number $port"
        return 1
    end
    test $port -ge 1 -a $port -le 65535; or begin
        echo "[ERROR] port must be between 1 and 65535"
        return 1
    end

    # guard: no kill flag
    set -q _flag_kill; or begin
        lsof -iTCP:$port -sTCP:LISTEN
        return 0
    end

    # guard: no process listening on port
    set pids (lsof -t -iTCP:$port -sTCP:LISTEN 2>/dev/null)
    test (count $pids) -eq 0; and begin
        echo "[INFO] no process is LISTENing port $port."
        return 0
    end

    echo "[INFO] found process(es) on port $port:"
    for pid in $pids
        echo "    PID $pid: "(ps -p $pid -o pid=,user=,comm=,args=)
    end

    # gracefully terminate
    for pid in $pids
        echo "[INFO] sending SIGTERM to PID $pid..."
        sudo kill -TERM $pid 2>/dev/null
    end

    sleep 2

    # force kill if still running
    for pid in $pids
        kill -0 $pid 2>/dev/null; and begin
            echo "[INFO] PID $pid still running; sending SIGKILL..."
            sudo kill -KILL $pid 2>/dev/null
        end
    end
end
