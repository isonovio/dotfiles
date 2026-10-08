function pkgs-upgrade
    guard-binary mise; or return 1
    # guard-binary brew; or return 1
    # guard-binary rustup; or return 1
    # guard-binary cargo; or return 1
    # guard-binary pip; or return 1
    # guard-binary pip-review; or return 1
    # guard-binary uv; or return 1
    guard-binary espanso; or return 1

    set pkgs \
        mise "mise run maintain" \
        # homebrew "brew update; brew upgrade" \
        # rustup "rustup update" \
        # cargo "cargo install-update -a" \
        # pip "pip-review --auto" \
        # uv "uv tool upgrade --all" \
        espanso "espanso package update all"

    for i in (seq 1 2 (count $pkgs))
        set name $pkgs[$i]
        set cmd $pkgs[(math $i + 1)]

        set_color blue
        string repeat -n $COLUMNS _
        echo "UPDATING $name PACKAGES"
        string repeat -n $COLUMNS ‾
        set_color normal

        eval $cmd
    end
end
