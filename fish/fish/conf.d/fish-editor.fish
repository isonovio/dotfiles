if status is-interactive
    if command -q hx
        set -Ux EDITOR hx
    end
    if command -q zed
        set -Ux VISUAL zed
    end
end
