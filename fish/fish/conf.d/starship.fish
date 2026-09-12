if status is-interactive
    if command -q starship
        # overrides fish_prompt
        starship init fish | source
    end
end
