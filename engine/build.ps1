# =============================================================
# FILE: build.ps1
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

# Name of the program without .asm
param([Parameter(Mandatory)][string]$Name)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Folders of the engine and of its finished parts
$Engine = $PSScriptRoot
$Parts = "$Engine\parts"

# Stop if the last program failed
function Assert-Success([string]$Step) {
    if ($LASTEXITCODE) { throw "$Step failed" }
}

# Assemble all parts of the engine
$null = New-Item -ItemType Directory -Force $Parts
foreach ($File in Get-ChildItem "$Engine\*.asm") {
    nasm -f win64 "-I$Engine/" $File.FullName -o "$Parts\$($File.BaseName).obj"
    Assert-Success $File.Name
}

# Assemble the program
nasm -f win64 "-I$Engine/" "$Name.asm" -o "$Name.obj"
Assert-Success "$Name.asm"

# Link everything
gcc "$Name.obj" (Get-ChildItem "$Parts\*.obj").FullName -o "$Name.exe" "-L$Engine\..\lib" -lraylib -lopengl32 -lgdi32 -lwinmm
Assert-Success "Linking"
Write-Host "Built: $Name.exe"
