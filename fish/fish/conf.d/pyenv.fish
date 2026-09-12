if status is-interactive
    if command -q pyenv
        pyenv init - fish | source
    end
end
