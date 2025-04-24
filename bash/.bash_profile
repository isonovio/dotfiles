#prompt
export PS1="\u:\W> "

# workspace dir
export WORKSPACE="$HOME/Library/CloudStorage/FilenSync/Workspace"
alias ws="cd $WORKSPACE"

# homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# move dir
if [[ "$PWD" == "$HOME" ]]; then
    cd "$HOME/mydir"
fi
