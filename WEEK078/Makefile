# =============================================================
# FILE: Makefile
#
# DESCRIPTION:
# Build the programs of this week.
#
# BRIEF:
# make        builds every working program with the engine.
# make NAME   builds one program, broken.asm included.
# make clean  removes the programs and object files.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 28, 2026
# UPDATE DATE: December 28, 2026
# =============================================================

# Programs of this week
PROGRAMS := walker above actions frame fixed rooms broken things lists

# Build every program but broken.asm by default
all: $(filter-out broken,$(PROGRAMS))

# Build one program together with the engine
$(PROGRAMS):
	../engine/build.sh $@

# Remove the programs and the object files
clean:
	rm -f $(PROGRAMS) *.obj *.exe

# Mark the rules that do not make a file
.PHONY: all clean $(PROGRAMS)
