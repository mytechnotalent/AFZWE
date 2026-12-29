# =============================================================
# FILE: Makefile
#
# DESCRIPTION:
# Build the programs of this week.
#
# BRIEF:
# make        builds every working program with NASM/GCC.
# make NAME   builds one program, broken.asm included.
# make clean  removes the programs and object files.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 28, 2026
# UPDATE DATE: December 28, 2026
# =============================================================

# Programs of this week
PROGRAMS := room down fall digits evens order hail stairs sum fixed table trace broken count gaps endless

# Build every program but broken.asm by default
all: $(filter-out broken,$(PROGRAMS))

# Assemble a program into an object file
%.obj: %.asm
	nasm -f win64 $< -o $@

# Link a program from its object file
%.exe: %.obj
	gcc $< -o $@

# Remove the programs and the object files
clean:
	rm -f $(PROGRAMS) *.obj *.exe

# Mark the rules that do not make a file
.PHONY: all clean
