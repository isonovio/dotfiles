function ipynb-to-tex-snippets
    # Check argument count
    if test (count $argv) -ne 1
        echo "Usage: ipynb-to-tex-snippets <input_file.ipynb>"
        return 1
    end

    set input_file $argv[1]

    # Check if input file exists
    if not test -f $input_file
        echo "Error: Input file '$input_file' does not exist"
        return 1
    end

    # Derive output filename (remove extension)
    set output_file (string replace -r '\.ipynb$' '' $input_file).tex

    # Convert notebook to LaTeX
    jupyter nbconvert \
        --to latex \
        --output $output_file \
        $input_file

    # Verify output file was created
    if not test -f $output_file
        echo "Error: Output file '$output_file' was not created"
        return 1
    end

    # Post-process LaTeX file
    # 1. Remove lines before \begin{document}
    # 2. Remove \maketitle and \end{document}
    # 3. Make section commands unnumbered
    sed -i.bak \
        -e '1,/\\begin{document}/d' \
        -e '/\\maketitle/d' \
        -e '/\\end{document}/d' \
        -e 's/\\section{/\\section*{/g' \
        -e 's/\\subsection{/\\subsection*{/g' \
        -e 's/\\subsubsection{/\\subsubsection*{/g' \
        $output_file

    if test $status -eq 0
        echo "File processed successfully. Output saved to '$output_file'"
        rm $output_file.bak
    else
        echo "Error occurred while processing the file"
        return 1
    end
end
