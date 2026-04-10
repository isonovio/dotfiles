function clang-setup-cpp --argument-names binary_name
    test "$binary_name"; and begin
        echo (set_color yellow)"[WARN] project binary name is not provided; default to 'main'"(set_color normal)
        set binary_name main
    end

    set files \
        .gitignore \
        build \
        .clangd \
        'CompileFlags:
    Add:
        - -std=c++23
        - -Wall
        - -Wextra
        - -Werror
        - -Wpedantic

Diagnostics:
    UnusedIncludes: Strict
    MissingIncludes: Strict' \
        .clang-format \
        'BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 80' \
        CMakeLists.txt \
        'cmake_minimum_required(VERSION 4.3.1)
set(CMAKE_CXX_STANDARD 26)
project('$binary_name')

add_executable('$binary_name' '$binary_name'.cpp)' \
        justfile \
        'BINARY := "'$binary_name'"

check:
    #!/bin/sh
    SDK_PATH=$(xcrun --show-sdk-path)
    find . -type d -name build -prune -o -type f \( -name "*.h" -o -name "*.cpp" -o -name "*.hpp" \) -print0 \
        | xargs -0 -n1 include-what-you-use -isysroot $SDK_PATH -x c++-header -std=c++23 --

build: check
    cmake -DCMAKE_BUILD_TYPE=Release -S . -B ./build
    cmake --build ./build

run: build
    ./build/{{ BINARY }}

clean:
    rm -rf ./build' \
        $binary_name.cpp \
        'int main() { return 0; }'

    for i in (seq 1 2 (count $files))
        set file_name $files[$i]
        set file_content $files[(math $i + 1)]

        echo (set_color blue)"Creating $file_name..."(set_color normal)
        echo $file_content >$file_name
        echo (set_color green)"✓ Created $file_name"(set_color normal)
    end
end
