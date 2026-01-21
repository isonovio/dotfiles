# PERFECTED

function pkgs-upgrade
    set pkgs \
        homebrew "brew update; brew upgrade" \
        rustup "rustup update" \
        cargo "cargo install-update -a" \
        pip "pip-review --auto" \
        uv "uv tool upgrade --all" \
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
