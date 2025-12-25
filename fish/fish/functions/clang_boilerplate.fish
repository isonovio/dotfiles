#!/usr/bin/env fish
function clang_boilerplate
    # Create .clangd file
    echo "Creating .clangd..."
    echo "CompileFlags:
    Add:
        - -xc
        - -std=c11
        - -Wall
        - -Wextra
        - -Werror
        - -pedantic" >.clangd
    echo "✓ Created .clangd"

    # Create .clang-format file
    echo "Creating .clang-format..."
    echo "BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 80" >.clang-format
    echo "✓ Created .clang-format"

    # Create Makefile
    echo "Creating Makefile..."
    echo "CC = gcc
CFLAGS = -std=c11 -Wall -Wextra -Werror -pedantic

TARGET = main
MODULES = string_list

OBJS = \$(TARGET).o \$(addsuffix .o,\$(MODULES))
HEADERS = \$(addsuffix .h,\$(MODULES))

\$(TARGET): \$(OBJS)
	\$(CC) \$(CFLAGS) -o \$(TARGET) \$(OBJS)

%.o: %.c \$(HEADERS)
	\$(CC) \$(CFLAGS) -c \$<

clean:
	rm -f *.o \$(TARGET)" >Makefile
    echo "✓ Created Makefile"

    echo ""
    echo "✓ All boilerplate files created successfully!"
    echo ""
    echo "Files created:"
    echo "  - .clangd (clangd configuration)"
    echo "  - .clang-format (code formatting rules)"
    echo "  - Makefile (build configuration)"
end
