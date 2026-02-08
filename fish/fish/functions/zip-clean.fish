function zip-clean --argument-names folder
    guard-darwin; or return 1

    # guard: folder is provided
    test (count $argv) -eq 1; or begin
        echo "usage: zip-clean <folder>" >&2
        return 1
    end
    guard-dir "$folder"; or return 1

    set zipname (basename "$folder").zip

    # COPYFILE_DISABLE prevents __MACOSX and ._ files
    env COPYFILE_DISABLE=1 zip -r "$zipname" "$folder" -x "*.DS_Store" -x "*/.git/*"
end
