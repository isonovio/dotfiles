function haskell-deploy-local
    # Check argument
    if test (count $argv) -lt 1
        echo "Usage: haskell-deploy-local <binary-name>"
        return 1
    end

    set binary_name $argv[1]
    set destination_dir /usr/local/bin

    # Remove old builds
    echo "Removing old builds..."
    cabal clean; or return 1

    # Build the project
    echo "Running cabal build..."
    cabal build; or return 1

    # Locate the binary
    set binary (find dist-newstyle/build/ -type f -name $binary_name 2>/dev/null)

    if test -z "$binary"
        echo "Error: Could not find the binary after building."
        return 1
    end

    echo "Binary found: $binary"

    # Remove old binary if it exists
    if test -f "$destination_dir/$binary_name"
        echo "Removing old binary..."
        sudo rm "$destination_dir/$binary_name"; or return 1
    end

    # Copy the binary to destination
    echo "Moving binary to $destination_dir..."
    sudo cp "$binary" "$destination_dir/$binary_name"; or return 1

    echo "Binary moved successfully to $destination_dir."
end
