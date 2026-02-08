function markdown-reverse-h2 --argument-names input_file
    test (count $argv) -eq 1; or begin
        echo "usage: markdown-reverse-h2e <input-file>"
        return 1
    end
    guard-file "$input_file"; or return 1
    string match -q '*.md' "$input_file"; or begin
        echo "[ERROR]: '$input_file' is not a markdown file"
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
