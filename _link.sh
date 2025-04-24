while read -r src dest; do
    srcpath=$(eval echo $src)
    destpath=$(eval echo $dest)
    if [ -e "$destpath" ]; then
        echo "$dest already exists, overwriting with $src"
        ln -sf "$srcpath" "$destpath"
    else
        echo "linking $src to $dest"
        ln -s "$srcpath" "$destpath"
    fi
done < _symlinks.txt
