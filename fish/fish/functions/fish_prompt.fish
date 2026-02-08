function fish_prompt
    echo (set_color green)(string repeat -n $COLUMNS _)(set_color normal)
    echo (set_color yellow)(whoami)(set_color normal)": "(set_color blue)(basename (pwd))(set_color normal)
    echo -n "> "
end
