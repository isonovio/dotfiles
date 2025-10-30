function fish_greeting
    set_color magenta
    echo -n "Hoi, kameraad "
    set_color yellow
    echo -n (whoami)
    set_color magenta
    echo -n "! Welkom bij de "
    set_color cyan
    echo -n fish
    set_color magenta
    echo -n " shell."
    set_color normal
    echo
end
