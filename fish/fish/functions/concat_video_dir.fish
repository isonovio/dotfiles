function concat_video_dir
    # Check argument
    if test (count $argv) -ne 1
        echo "Usage: concat_mp4_dir <directory>"
        return 1
    end

    set dir $argv[1]

    # Ensure directory exists
    if not test -d $dir
        echo "Error: '$dir' is not a directory"
        return 1
    end

    # Get folder name (for output file)
    set folder_name (basename (realpath $dir))

    # Move into directory
    pushd $dir >/dev/null

    # Find and sort mp4 files, write to list.txt
    ls *.mp4 ^/dev/null | sort | while read -l file
        echo "file '$file'"
    end >list.txt

    # Ensure list.txt is not empty
    if not test -s list.txt
        echo "Error: No .mp4 files found in $dir"
        popd >/dev/null
        return 1
    end

    # Run ffmpeg
    ffmpeg -f concat -safe 0 -i list.txt -c copy "$folder_name.mp4"

    popd >/dev/null
end
