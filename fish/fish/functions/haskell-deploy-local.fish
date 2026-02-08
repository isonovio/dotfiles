function haskell-deploy-local --argument-names binary_name
    guard-binary cabal; or return 1
    guard-binary fd; or return 1

    test (count $argv) -eq 1; or begin
        echo "usage: haskell-deploy-local <binary-name>"
        return 1
    end

    set destination_dir /usr/local/bin
    set destination_path (path normalize "$destination_dir/$binary_name")
    set build_dir dist-newstyle/build

    echo "running 'cabal clean'..."
    cabal clean; or return 1

    echo "running 'cabal build'..."
    cabal build; or return 1

    fd --type file $binary_name $build_dir | head -n 1 | read binary
    test -z "$binary"; and begin
        echo "[ERROR] could not find the binary after building."
        return 1
    end
    echo "Located binary at $binary"

    test -f "$destination_path"; and begin
        echo "removing old binary at $destination_path..."
        sudo rm "$destination_path"; or return 1
    end

    echo "moving binary to $destination_dir..."
    sudo cp "$binary" "$destination_path"; or return 1
end
