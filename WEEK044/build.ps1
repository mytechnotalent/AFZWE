# =============================================================
# FILE: build.ps1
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

# The program to build, or empty to build them all
param([string]$Name = "")

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Programs of this week
$Programs = @("price_fixed", "counted", "tests", "pointer_fixed", "pointer", "twins_fixed", "beeps", "treasure", "beeps_fixed", "highest_fixed", "highest", "half_fixed", "twins", "price", "half")

# Build one program from its assembly file
function Build-Program([string]$Program) {
    nasm -f win64 "$Program.asm" -o "$Program.obj"
    if ($LASTEXITCODE) { throw "NASM failed on $Program.asm" }
    gcc "$Program.obj" -o "$Program.exe"
    if ($LASTEXITCODE) { throw "GCC failed on $Program.obj" }
    Write-Host "Built: $Program.exe"
}

# Build the named program, or every program but broken.asm
Push-Location $PSScriptRoot
try { if ($Name) { Build-Program $Name } else { foreach ($P in $Programs) { if ($P -ne "broken") { Build-Program $P } } } }
finally { Pop-Location }
