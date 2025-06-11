CARGO_PATH=~/.dotfiles/cargo/cargo.txt
cargo install --list > $CARGO_PATH

BREWFILE_PATH=~/.dotfiles/homebrew/Brewfile
brew bundle dump --force --file=$BREWFILE_PATH
