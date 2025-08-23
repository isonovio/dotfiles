# Fish config file (~/.config/fish/config.fish)

######## Fish Shell ########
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

######## Ghostty Terminal ########
# Terminfo
if test "$TERM" = xterm-ghostty
    function ssh
        env TERM=xterm-256color command ssh $argv
    end
end

######## Applications ########
# Local
fish_add_path "$HOME/.local/bin"

# Homebrew
fish_add_path /opt/homebrew/bin

# Cargo
fish_add_path "$HOME/.cargo/bin"

# Pyenv
pyenv init - fish | source

# Starship
starship init fish | source

# trash
alias rm='trash'

# Ripgrep
alias grep='rg'

# Fd
alias find='fd'

# Bat
alias cat='bat'

# Eza
alias ls='eza'

# Dust
alias du='dust'

# Zoxide
zoxide init fish --cmd cd | source

# fnm
fnm env --use-on-cd --shell fish | source

set NODE_COMPILE_CACHE "$HOME/.cache/nodejs-compile-cache"

######## Workspace ########
# Set workspace dir
set WORKSPACE "$HOME/Files/workspace"
function ws
    cd $WORKSPACE
end

# Initial directory
if test (pwd) = $HOME
    cd ~/Downloads
end
