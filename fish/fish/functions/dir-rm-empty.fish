function dir-rm-empty --description 'List or delete empty directories under a path'
    argparse --min-args=1 --max-args=1 y/yes -- $argv; or return

    set -l root "$argv[1]"
    if not test -d "$root"
        echo "[ERROR] not a directory: $root" >&2
        return 1
    end

    string match -q '/*' -- "$root"; or set root "./$root"

    string match -q '*/' -- "$root"; or set root "$root/"

    set -l delete_action
    set -ql _flag_yes; and set delete_action -delete

    # -P skips links within it;
    # -depth removes parents that are emptied by deleting empty children.
    command find -P "$root" -depth -mindepth 1 -type d -empty -print $delete_action
end
