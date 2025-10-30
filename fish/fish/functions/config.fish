# Fish config file (~/.config/fish/config.fish)

# Add local binaries to $PATH
fish_add_path "$HOME/.local/bin"

# Initial directory
if test (pwd) = $HOME
    cd ~/Downloads
end
