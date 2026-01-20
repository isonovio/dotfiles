# PERFECTED

function pkgs-upgrade
    function header -a name
        set_color blue
        string repeat -n $COLUMNS _
        echo "UPDATING $name PACKAGES"
        string repeat -n $COLUMNS ‾
        set_color normal
    end

    header homebrew
    brew update
    brew upgrade

    header rustup
    rustup update

    header cargo
    cargo install-update -a

    header pip
    pip-review --auto

    header uv
    uv tool upgrade --all

    header espanso
    espanso package update all
end
