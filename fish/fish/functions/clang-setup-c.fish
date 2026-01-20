# PERFECTED

function clang-setup-c
    # Create .clangd file
    echo "Creating .clangd..."
    echo "CompileFlags:
    Add:
        - -xc
        - -std=c23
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
CFLAGS = -std=c23 -Wall -Wextra -Werror -pedantic

TARGET = main
MODULES = mod1

OBJS = \$(TARGET).o \$(addsuffix .o,\$(MODULES))
HEADERS = \$(addsuffix .h,\$(MODULES))

\$(TARGET): \$(OBJS)
	\$(CC) \$(CFLAGS) -o \$(TARGET) \$(OBJS)

%.o: %.c \$(HEADERS)
	\$(CC) \$(CFLAGS) -c \$<

clean:
	rm -f *.o \$(TARGET)" >Makefile
    echo "✓ Created Makefile"
end
