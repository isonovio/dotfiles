function markdown-reverse-h2 --argument-names input_file
    if test -z "$input_file"
        echo "Usage: markdown-reverse-h2e <input-file.md>"
        return 1
    end

    # extract the filename without extension
    # create output filename
    set output_file (string replace -r '\.[^.]*$' '' "$input_file").reversed.md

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
