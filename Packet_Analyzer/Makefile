############## LLM Generated Code Begins ##############
# =============================================================================
# Generic Makefile for the CShark Project
#
# This Makefile automatically finds all .c files in the current directory,
# compiles them, and links them into a single executable. It also handles
# dependencies on header files.
# =============================================================================

# --- Compiler and Flags ---

# The C compiler to use
CC := gcc

# Compiler flags:
# -g       -> Adds debugging information for GDB
# -Wall    -> Enables all standard compiler warnings
# -Wextra  -> Enables some extra, useful warnings
# -std=c11 -> Use the C11 standard
CFLAGS := -g -Wall -Wextra -std=c11

# Linker flags:
# -lpcap   -> Links against the Packet Capture library (libpcap)
#             This is ESSENTIAL for your project.
LDFLAGS := -lpcap

# --- Project Files ---

# The name of the final executable
TARGET := cshark

# Find all .c source files in the current directory
SRCS := $(wildcard *.c)

# Generate a list of object (.o) files from the source files
# e.g., "main.c parser.c" becomes "main.o parser.o"
OBJS := $(SRCS:.c=.o)

# --- Build Rules ---

# The default rule, executed when you just run "make"
# This rule states that the 'all' target depends on our final executable.
all: $(TARGET)

# Rule for linking all the object files into the final executable
# The command is: gcc [flags] -o cshark main.o parser.o ... -lpcap
$(TARGET): $(OBJS)
	@echo "==> Linking..."
	$(CC) $(CFLAGS) -o $(TARGET) $(OBJS) $(LDFLAGS)
	@echo "==> Build complete. Executable is '$(TARGET)'."

# Pattern rule for compiling a .c file into a .o file
# This tells 'make' how to create a .o file from a .c file.
# The command is: gcc [flags] -c -o file.o file.c
%.o: %.c
	@echo "==> Compiling $<..."
	$(CC) $(CFLAGS) -c -o $@ $<

# --- Housekeeping ---

# Rule for cleaning up the directory
# Removes the executable and all object files
clean:
	@echo "==> Cleaning up project files..."
	rm -f $(TARGET) $(OBJS)
	@echo "==> Done."

# Phony targets are not real files. This prevents 'make' from getting
# confused if a file named 'clean' or 'all' ever exists.
.PHONY: all clean

############## LLM Generated Code Ends ################
