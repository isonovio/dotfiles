function ipynb-to-tex-snippets --argument-names input_file
    if test -z "$input_file"
        echo "usage: ipynb-to-tex-snippets <input_file.ipynb>"
        return 1
    end
    if not test -f "$input_file"
        echo "[ERROR]: '$input_file' does not exist"
        return 1
    end

    set output_file (string replace -r '\.ipynb$' '' "$input_file").tex
    jupyter nbconvert \
        --to latex \
        --output $output_file \
        "$input_file"
    if not test -f $output_file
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
    if test $exit_code -ne 0
        echo "[ERROR] post-processing failed"
        return 1
    end

    echo "[INFO] output saved to '$output_file'"
    rm $output_file.bak
end
