if status is-interactive
    if command -q bat
        abbr --add cat 'bat'
    end
end
