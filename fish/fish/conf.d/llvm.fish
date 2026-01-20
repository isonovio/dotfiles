fish_add_path --prepend /opt/homebrew/opt/llvm/bin
set -x LDFLAGS -L/opt/homebrew/opt/llvm/lib
set -x CPPFLAGS -I/opt/homebrew/opt/llvm/include
set -x CMAKE_PREFIX_PATH /opt/homebrew/opt/llvm
