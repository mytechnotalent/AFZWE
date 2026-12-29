#!/bin/bash
# =============================================================
# FILE: build.sh
#
# DESCRIPTION:
# Build the programs of this week.
#
# BRIEF:
# NASM assembles each program into an object file and GCC
# links it into an executable. Give the name of one program
# to build just that one, or no name to build every working
# program. The file broken.asm is left out on purpose.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 28, 2026
# UPDATE DATE: December 28, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folder of this week and its programs
HERE="$(cd "$(dirname "$0")" && pwd)"
PROGRAMS="price_fixed counted tests pointer_fixed pointer twins_fixed beeps treasure beeps_fixed highest_fixed highest half_fixed twins price half"

# Build one program from its assembly file
build() {
    nasm -f win64 "$1.asm" -o "$1.obj"
    gcc "$1.obj" -o "$1.exe"
    echo "Built: $1.exe"
}

# Build the named program, or every program but broken.asm
cd "$HERE"
if [ "${1:-}" ]; then
    build "$1"
else
    for PROGRAM in $PROGRAMS; do
        if [ "$PROGRAM" != "broken" ]; then build "$PROGRAM"; fi
    done
fi
