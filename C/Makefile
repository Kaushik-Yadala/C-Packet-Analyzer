# =============================================================================
# Makefile for the Office Bakery Simulation
# =============================================================================

# --- Compiler and Flags ---

# The C compiler to use (GNU C Compiler)
CC = gcc

# Compiler flags:
# -Wall:  Enable all warnings, which is good practice for catching potential bugs.
# -g:     Include debugging information in the executable (for use with gdb).
# -std=c11: Use the C11 standard.
# -pthread: This is CRUCIAL. It tells the compiler to link against the
#           POSIX threads library, which is necessary for creating and
#           managing threads (pthreads).
CFLAGS = -Wall -g -std=c11 -pthread


# --- Project Files ---

# The name of the final executable program
TARGET = bakery

# List of all C source files (.c) in the project
# This will automatically find all .c files in the current directory.
SRCS = bakery.c

# Automatically generate the object file names (.o) from the source file names
# e.g., "bakery.c" becomes "bakery.o"
OBJS = $(SRCS:.c=.o)


# --- Build Rules ---

# The default rule, which is executed when you just type "make".
# It depends on the final executable, so it will trigger the rule to build it.
# .PHONY means that "all" is a special target, not an actual file named "all".
.PHONY: all
all: $(TARGET)

# Rule to link the object files into the final executable.
# This rule runs after all the object files have been compiled.
# It links the object files and includes the pthread library.
$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $(TARGET) $(OBJS)

# Generic rule to compile a .c source file into a .o object file.
# This says "to create a file that ends in .o, find the corresponding .c file".
# The "-c" flag tells gcc to compile but not link.
# "$@" is a special variable that means "the target file name" (e.g., bakery.o).
# "$<" is a special variable that means "the first dependency" (e.g., bakery.c).
%.o: %.c bakery.h
	$(CC) $(CFLAGS) -c -o $@ $<


# --- Cleanup Rule ---

# This rule cleans up the directory by removing generated files.
# It is executed when you type "make clean".
.PHONY: clean
clean:
	@echo "Cleaning up generated files..."
	rm -f $(OBJS) $(TARGET)
	@echo "Done."
