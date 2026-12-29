# =============================================================
# FILE: build.ps1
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

# The program to build, or empty to build them all
param([string]$Name = "")

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Programs of this week
$Programs = @("ghost", "pattern", "colors", "gray", "fixed", "missing", "canvas", "sprite", "broken", "floor")

# Build one program together with the engine
function Build-Program([string]$Program) {
    & "$PSScriptRoot/../engine/build.ps1" $Program
}

# Build the named program, or every program but broken.asm
Push-Location $PSScriptRoot
try { if ($Name) { Build-Program $Name } else { foreach ($P in $Programs) { if ($P -ne "broken") { Build-Program $P } } } }
finally { Pop-Location }
