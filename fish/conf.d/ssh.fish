# Terminfo
if test "$TERM" = xterm-ghostty
    function ssh
        env TERM=xterm-256color command ssh $argv
    end
end
