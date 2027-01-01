if status is-interactive
    if command -q sk
        function __skim_follow_theme --on-variable fish_terminal_color_theme
            set --global --export SKIM_DEFAULT_OPTIONS --color=$fish_terminal_color_theme
        end
    end
end
