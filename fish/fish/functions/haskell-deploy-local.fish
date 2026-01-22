# Perfected

function haskell-deploy-local --argument-names binary_name
    if test -z "$binary_name"
        echo "Usage: haskell-deploy-local <binary-name>"
        return 1
    end

    set destination_dir /usr/local/bin
    set destination_path (path normalize "$destination_dir/$binary_name")
    set build_dir dist-newstyle/build

    echo "Running 'cabal clean'..."
    cabal clean; or return 1

    echo "Running 'cabal build'..."
    cabal build; or return 1

    fd --type file $binary_name $build_dir | head -n 1 | read binary
    if test -z "$binary"
        echo "Error: Could not find the binary after building."
        return 1
    end
    echo "Located binary at $binary"

    if test -f "$destination_path"
        echo "Removing old binary at $destination_path..."
        sudo rm "$destination_path"; or return 1
    end

    echo "Moving binary to $destination_dir..."
    sudo cp "$binary" "$destination_path"; or return 1
end
