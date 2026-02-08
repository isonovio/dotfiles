function ipynb-to-tex-snippets --argument-names input_file
    guard-darwin; or return 1
    guard-binary jupyter; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: ipynb-to-tex-snippets <input_file>"
        return 1
    end
    guard-file "$input_file"; or return 1
    string match -q '*.ipynb' "$input_file"; or begin
        echo "[ERROR]: '$input_file' is not an ipynb file"
        return 1
    end

    set output_file (string replace -r '\.ipynb$' '' "$input_file").tex
    jupyter nbconvert \
        --to latex \
        --output $output_file \
        "$input_file"
    test -f $output_file; or begin
        echo "[ERROR]: '$output_file' was not created"
        return 1
    end

    # post-process LaTeX file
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
    set exit_code $status
    test $exit_code -eq 0; or begin
        echo "[ERROR] post-processing failed"
        return 1
    end

    echo "[INFO] output saved to '$output_file'"
    rm $output_file.bak
end
