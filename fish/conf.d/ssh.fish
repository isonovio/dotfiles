# Terminfo
if test "$TERM" = xterm-ghostty
    abbr --add ssh 'env TERM=xterm-256color command ssh'
    # function ssh
    #     env TERM=xterm-256color command ssh $argv
    # end
end
