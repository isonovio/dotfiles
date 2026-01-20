# PERFECTED

function zip-clean --argument-names folder
    # guard: folder is provided
    if test -z $folder
        echo "usage: zip-clean <folder>" >&2
        return 1
    end

    # guard: folder exists
    if not test -d "$folder"
        echo "Error: Directory '$folder' does not exist" >&2
        return 1
    end

    # guard: system is macOS
    if test (uname) != Darwin
        echo "Error: system is not macOS" >&2
        return 1
    end

    set zipname (basename "$folder").zip

    # COPYFILE_DISABLE prevents __MACOSX and ._ files
    env COPYFILE_DISABLE=1 zip -r "$zipname" "$folder" -x "*.DS_Store" -x "*/.git/*"
end
