function fish_prompt
    set_color green
    string repeat -n $COLUMNS _
    set_color yellow
    echo -n (whoami)
    set_color normal
    echo -n ": "
    set_color blue
    echo (basename (pwd))
    set_color normal
    echo -n "> "
end
