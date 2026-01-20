# PERFECTED

function clang-setup-cpp --argument-names name
    if not test $name
        echo (set_color red)"project name is not provided; default to 'projname'"(set_color normal)
        set name projname
    end

    # Create .clangd file
    echo "Creating .clangd..."
    echo "CompileFlags:
    Add:
        - -std=c++23
        - -Wall
        - -Wextra
        - -Werror
        - -Wpedantic

    Diagnostics:
        UnusedIncludes: Strict
        MissingIncludes: Strict" >.clangd
    echo "✓ Created .clangd"

    # Create .clang-format file
    echo "Creating .clang-format..."
    echo "BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 80" >.clang-format
    echo "✓ Created .clang-format"

    # Create Makefile
    echo "Creating CMakeLists.txt..."
    echo "cmake_minimum_required(VERSION 3.5)
    set(CMAKE_CXX_STANDARD 23)
    project($name)

    add_executable($name $name.cpp)" >CMakeLists.txt
    echo "✓ Created CMakeLists.txt"
end
