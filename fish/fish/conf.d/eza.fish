if status is-interactive
    if command -q eza
        abbr --add ls 'eza'
    end
end
