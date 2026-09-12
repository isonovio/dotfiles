if status is-interactive
    if command -q rg
        abbr --add grep rg
    end
end
