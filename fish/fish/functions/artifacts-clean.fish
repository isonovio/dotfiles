function artifacts-clean --description "List or delete build folders that sit next to their project file"
    guard-binary fd; or return 1
    guard-binary dust; or return 1

    argparse --max-args=1 y/yes -- $argv; or begin
        echo "usage: artifacts-clean [--yes] [dir]" >&2
        return 1
    end

    set WORKSPACE ~/files/workspace

    set dir $argv[1]
    test -n "$dir"; or set dir $WORKSPACE
    guard-dir "$dir"; or return 1

    set folders (__artifacts_find "$dir")
    test (count $folders) -gt 0; or begin
        echo "[INFO] no build folders under $dir"
        return 0
    end

    dust --depth 0 $folders

    set -q _flag_yes; or begin
        echo "[INFO] nothing deleted; add --yes to delete them"
        return 0
    end

    rm -rf $folders; or return 1
    echo "[INFO] folders deleted: "(count $folders)
end

function __artifacts_find --argument-names dir
    fd --hidden --no-ignore --type file \
        --exclude .git --exclude target --exclude node_modules --exclude .venv --exclude dist-newstyle \
        '^(Cargo\.toml|package\.json|pyproject\.toml|.+\.cabal)$' "$dir" \
        | while read project_file
        path dirname "$project_file" | read project
        switch (path basename "$project_file")
            case Cargo.toml
                echo "$project/target"
            case package.json
                echo "$project/node_modules"
            case pyproject.toml
                echo "$project/.venv"
            case '*.cabal'
                echo "$project/dist-newstyle"
        end
    end \
        | sort -u \
        | path filter --type dir
end
