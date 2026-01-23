# PERFECTED

function clang-setup-cpp --argument-names binary_name
    if not test $binary_name
        echo (set_color red)"project binary_name is not provided; default to 'projbinary_name'"(set_color normal)
        set binary_name projbinary_name
    end

    set files \
        .clangd \
        "CompileFlags:
    Add:
        - -std=c++23
        - -Wall
        - -Wextra
        - -Werror
        - -Wpedantic

Diagnostics:
    UnusedIncludes: Strict
    MissingIncludes: Strict" \
        .clang-format \
        "BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 80" \
        CMakeLists.txt \
        "cmake_minimum_required(VERSION 3.5)
set(CMAKE_CXX_STANDARD 23)
project($binary_name)

add_executable($binary_name $binary_name.cpp)" \
        justfile \
        "BINARY := \"$binary_name\"

build:
    cmake -DCMAKE_BUILD_TYPE=Release -S . -B ./build
    cmake --build ./build

run:
    ./build/{{ BINARY }}

br:
    just build
    just run

clean:
    rm -rf ./build" \
        $binary_name.cpp \
        "int main() { return 0; }"

    for i in (seq 1 2 (count $files))
        set file_name $files[$i]
        set file_content $files[(math $i + 1)]

        echo (set_color blue)"Creating $file_name..."(set_color normal)
        echo $file_content >$file_name
        echo (set_color green)"✓ Created $file_name"(set_color normal)
    end
end
