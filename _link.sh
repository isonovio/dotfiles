# Define color codes
BLUE='\033[34m'
ORANGE='\033[38;5;214m'
RESET='\033[0m'

while read -r src dest; do
    srcpath=$(eval echo "$src")
    destpath=$(eval echo "$dest")
    if [ -e "$destpath" ] || [ -L "$destpath" ]; then
        echo "${BLUE}$dest${RESET} already exists, removing and overwriting with ${ORANGE}$src${RESET}"
        rm -rf -- "$destpath"
    else
        echo "linking ${ORANGE}$src${RESET} to ${BLUE}$dest${RESET}"
    fi
    ln -s "$srcpath" "$destpath"
done < _symlinks.txt
