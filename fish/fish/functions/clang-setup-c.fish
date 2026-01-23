# PERFECTED

function clang-setup-c
    set files \
        .clangd \
        "CompileFlags:
    Add:
        - -xc
        - -std=c23
        - -Wall
        - -Wextra
        - -Werror
        - -pedantic" \
        .clang-format \
        "BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 80" \
        Makefile \
        "CC = gcc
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
	rm -f *.o \$(TARGET)"

    for i in (seq 1 2 (count $files))
        set file_name $files[$i]
        set file_content $files[(math $i + 1)]

        echo (set_color blue)"Creating $file_name..."(set_color normal)
        echo $file_content >$file_name
        echo (set_color green)"✓ Created $file_name"(set_color normal)
    end
end
