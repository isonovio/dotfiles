# PERFECTED

function fish_prompt
    set separator (string repeat -n $COLUMNS _)
    echo (set_color green)$separator

    echo (set_color yellow)(whoami)(set_color normal)": "(set_color blue)(basename (pwd))(set_color normal)

    echo -n "> "
end
