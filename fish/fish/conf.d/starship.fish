if status is-interactive
    # overrides fish_prompt
    command -q starship; and starship init fish | source
end
