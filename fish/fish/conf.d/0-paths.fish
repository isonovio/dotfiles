# `0-` in the filename makes this file run first

fish_add_path --global \
    ~/.local/bin \
    ~/.local/cargo \
    ~/.local/python \
    ~/.ghcup/bin \
    /opt/homebrew/opt/llvm/bin \
    /opt/homebrew/bin \
    ~/.cargo/bin

if command -q mise
    if status is-interactive
        mise activate fish | source
    else
        mise activate fish --shims | source
    end
end
