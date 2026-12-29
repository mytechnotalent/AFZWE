#!/bin/bash
# =============================================================
# FILE: build.sh
#
# DESCRIPTION:
# Build the programs of this week.
#
# BRIEF:
# Each program is assembled and linked together with the
# engine. Give the name of one program to build just that
# one, or no name to build every working program. The file
# broken.asm is left out of the full build on purpose.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 28, 2026
# UPDATE DATE: December 28, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folder of this week and its programs
HERE="$(cd "$(dirname "$0")" && pwd)"
PROGRAMS="ghost pattern colors gray fixed missing canvas sprite broken floor"

# Build one program together with the engine
build() {
    "$HERE/../engine/build.sh" "$1"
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
