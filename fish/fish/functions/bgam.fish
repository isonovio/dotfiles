function bgam --description "background agents manager"
    guard-darwin; or return 1

    set PROGRAM_NAME yinong.bgam

    set usage "
bgam run <label> <cmd>
bgam attach <label>
bgam stop <label>
bgam restart <label>
bgam rm <label>
bgam ls
    "
    set RED (set_color red)
    set BLUE (set_color blue)
    set GREEN (set_color green)
    set NORMAL (set_color normal)

    set base_dir "$HOME/Library/$PROGRAM_NAME"
    mkdir -p $base_dir
    set log_dir "$HOME/Library/Logs/$PROGRAM_NAME"
    mkdir -p $log_dir
    set agent_dir "$HOME/Library/LaunchAgents"
    mkdir -p $agent_dir
    set gui "gui/"(id -u)

    set sub $argv[1]
    switch $sub
        case run
            set label $argv[2]
            set cmd $argv[3]
            if test -z $label; or test -z $cmd
                echo $usage
                return 1
            end
            echo $BLUE"[INFO] registering $label as '$cmd'"$NORMAL

            set record "$base_dir/$label.fish"
            echo $cmd >$record

            set logfile "$log_dir/$label.log"
            touch $logfile

            set plist "$agent_dir/$label.plist"
            echo '
<?xml version="1.0" encoding="UTF-8" ?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
    <dict>
        <key>Label</key>
        <string>'$label'</string>

        <key>ProgramArguments</key>
        <array>
            <string>/opt/homebrew/bin/fish</string>
            <string>-c</string>
            <string>'$cmd'</string>
        </array>

        <key>RunAtLoad</key>
        <true />

        <key>KeepAlive</key>
        <true />

        <key>StandardOutPath</key>
        <string>'$logfile'</string>

        <key>StandardErrorPath</key>
        <string>'$logfile'</string>
    </dict>
</plist>
            ' >$plist
            chmod 644 $plist

            launchctl bootout $gui/$label 2>&1
            launchctl bootstrap $gui $plist
            echo $BLUE"[INFO] running: $label"$NORMAL
            echo $BLUE"[INFO] logfile: $logfile"$NORMAL
            echo $BLUE"[INFO] plist:   $plist"$NORMAL
            return

        case attach
            set label $argv[2]
            if test -z $label
                echo $usage
                return 1
            end

            set logfile "$log_dir/$label.log"
            if not test -f $logfile
                echo $RED"[ERROR] '$label' has no logfile '$logfile'"$NORMAL
                return 1
            end

            echo $BLUE"[INFO] attached to '$label' at logfile '$logfile'"$NORMAL
            less +F $logfile
            return

        case stop
            set label $argv[2]
            if test -z $label
                echo $usage
                return 1
            end

            launchctl bootout $gui/$label 2>&1
            echo $BLUE"[INFO] stopped: $label"$NORMAL
            return

        case restart
            set label $argv[2]
            if test -z $label
                echo $usage
                return 1
            end

            set plist "$agent_dir/$label.plist"
            if not test -f $plist
                echo $RED"[ERROR] job not found: $label"$NORMAL
                return 1
            end

            launchctl bootout $gui/$label 2>&1
            launchctl bootstrap $gui $plist
            echo $BLUE"[INFO] restarted: $label"$NORMAL
            return

        case rm
            set label $argv[2]
            if test -z $label
                echo $usage
                return 1
            end

            echo $BLUE"[INFO] bootout: $label"$NORMAL
            launchctl bootout $gui/$label 2>&1

            set plist "$agent_dir/$label.plist"
            echo $BLUE"[INFO] remove: $plist"$NORMAL
            rm $plist 2>&1

            set record "$base_dir/$label.fish"
            echo $BLUE"[INFO] remove: $record"$NORMAL
            rm $record 2>&1

            set logfile "$log_dir/$label.log"
            echo $BLUE"[INFO] remove: $logfile"$NORMAL
            rm $logfile 2>&1
            return

        case ls
            for job in $base_dir/*.fish
                test -f $job; or continue
                set label (basename $job .fish)

                set job_status (launchctl print $gui/$label &>/dev/null; and echo $GREEN"running"$NORMAL; or echo $RED"stopped"$NORMAL)

                echo $label $job_status
            end
            return

        case '*'
            echo $usage
            return 1
    end
end
