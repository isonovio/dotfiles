# `0-` in the filename makes this file run first

fish_add_path --prepend ~/.local/python
fish_add_path --prepend ~/.local/cargo
fish_add_path --prepend ~/.local/bin

if test -d /opt/homebrew/bin
    fish_add_path --prepend /opt/homebrew/bin
end

if command -q mise
    if status is-interactive
        mise activate fish | source
    else
        mise activate fish --shims | source
    end
end
