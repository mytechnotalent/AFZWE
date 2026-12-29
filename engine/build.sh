#!/bin/bash
# =============================================================
# FILE: build.sh
#
# DESCRIPTION:
# Build one program of a lesson together with the engine.
#
# BRIEF:
# Assembles all parts of the engine and the program that you
# name, and links them with raylib. Call it in the folder of
# the lesson. A mistake stops it at once.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Name of the program without .asm
NAME="$1"

# Folders of the engine and of its finished parts
ENGINE="$(cd "$(dirname "$0")" && pwd)"
PARTS="$ENGINE/parts"

# Assemble all parts of the engine
mkdir -p "$PARTS"
for FILE in "$ENGINE"/*.asm; do
    nasm -f elf64 -I"$ENGINE/" "$FILE" -o "$PARTS/$(basename "$FILE" .asm).o"
done

# Assemble the program
nasm -f elf64 -I"$ENGINE/" "$NAME.asm" -o "$NAME.o"

# Link everything
gcc "$NAME.o" "$PARTS"/*.o -o "$NAME" -L"$ENGINE/../lib" -lraylib -lGL -lX11 -lm
echo "Built: $NAME"
