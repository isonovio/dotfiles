function markdown-reverse-h2
    set input_file $argv[1]

    if test -z "$input_file"
        echo "Usage: markdown-reverse-h2e <input-file.md>"
        return 1
    end

    # Extract the filename without extension and create output filename
    set basename (string replace -r '\.[^.]*$' '' (basename "$input_file"))
    set output_file (dirname "$input_file")/$basename.reversed.md

    awk '
    /^## / {
        section++
    }
    {
        content[section] = content[section] $0 "\n"
    }
    END {
        for (i = section; i >= 1; i--) {
            printf "%s", content[i]
        }
    }
    ' "$input_file" >"$output_file"
end
