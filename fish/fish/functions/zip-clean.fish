function zip-clean
    # 1. Require exactly one argument
    if test (count $argv) -ne 1
        echo "usage: zip-clean <folder>" >&2
        return 1
    end

    set folder $argv[1]

    # 2. Ensure system is macOS
    if test (uname) != Darwin
        echo "zip-clean: error: this command only works on macOS" >&2
        return 1
    end

    # 3. Ensure folder exists and is a directory
    if not test -d "$folder"
        echo "zip-clean: error: '$folder' is not a directory" >&2
        return 1
    end

    # 4. Output zip name
    set zipname (basename "$folder").zip

    # 5. Create zip without AppleDouble / metadata
    # COPYFILE_DISABLE prevents __MACOSX and ._ files
    env COPYFILE_DISABLE=1 zip -r "$zipname" "$folder" -x "*.DS_Store" -x "*/.git/*"
end
