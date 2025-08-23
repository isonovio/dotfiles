# Fish config file (~/.config/fish/config.fish)

# Add local binaries to $PATH
fish_add_path "$HOME/.local/bin"

# Set workspace dir
set WORKSPACE "$HOME/Files/workspace"
function ws
    cd $WORKSPACE
end

# Initial directory
if test (pwd) = $HOME
    cd ~/Downloads
end
