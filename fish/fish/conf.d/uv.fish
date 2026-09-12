if status is-interactive
    if command -q uv
        abbr --add uvr uv run
        abbr --add uvp uv run python
        abbr --add uvpm uv run python -m
        abbr --add uvib uv init --bare
    end
end
