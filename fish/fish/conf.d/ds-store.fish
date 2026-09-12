if test (uname) = Darwin
    if status is-interactive
        if command -q fd:
            abbr --add ds-store-fd "fd --hidden --no-ignore --case-sensitive --type f --glob '**/.DS_Store'"
            abbr --add ds-store-rm "fd --hidden --no-ignore --case-sensitive --type f --glob '**/.DS_Store' --exec rm -v"
        end
    end
end
