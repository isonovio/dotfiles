# Fish config file (~/.config/fish/config.fish)

# Prompt
function fish_prompt
    set_color green
    string repeat -n $COLUMNS _
    set_color yellow
    echo -n (whoami)
    set_color normal
    echo -n ": "
    set_color blue
    echo (basename (pwd))
    set_color normal
    echo -n "> "
end

# Greeting
function fish_greeting
    set_color magenta
    echo -n "Hoi, kameraad "
    set_color yellow
    echo -n (whoami)
    set_color magenta
    echo -n "! Welkom bij de "
    set_color cyan
    echo -n fish
    set_color magenta
    echo -n " shell."
    set_color normal
    echo
end

set EDITOR hx

# Local
fish_add_path "$HOME/.local/bin"

# Homebrew
fish_add_path /opt/homebrew/bin

# Cargo
fish_add_path "$HOME/.cargo/bin"

# Pyenv
pyenv init - fish | source

# Ghostty Terminfo
if test "$TERM" = xterm-ghostty
    function ssh
        env TERM=xterm-256color command ssh $argv
    end
end

# Zoxide
zoxide init fish --cmd cd | source

set NODE_COMPILE_CACHE "$HOME/.cache/nodejs-compile-cache"

# Set workspace dir
set WORKSPACE "$HOME/Library/CloudStorage/FilenSync/Workspace"
function ws
    cd $WORKSPACE
end

# Initial directory
if test (pwd) = $HOME
    cd ~/Downloads
end

# Commands to run in interactive sessions
if status is-interactive
end
