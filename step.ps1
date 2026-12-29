# =============================================================
# FILE: step.ps1
#
# DESCRIPTION:
# Watch a program of the course step by step in gdb.
#
# BRIEF:
# Builds a program of a week, or the small program of an
# instruction, and starts gdb. The program stands at the beginning
# of main. Type stepi to run one instruction, and quit to leave.
# Without a name you see all programs of the week.
#
#   .\step.ps1 1 works
#   .\step.ps1 15 first
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Number of the week and name of the program or the instruction
param([Parameter(Mandatory)][int]$Week, [string]$Name)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Find gcc and gdb of MSYS2, even if they are not in PATH
$env:PATH += ";C:\msys64\ucrt64\bin;C:\msys64\mingw64\bin"

# Folder of the week
$Folder = Join-Path $PSScriptRoot ("WEEK{0:d3}" -f $Week)
if (-not (Test-Path $Folder)) { throw "There is no week $Week." }
$Places = "$Folder\steps", $Folder

# Show the names if none was given
if (-not $Name) { return (Get-ChildItem $Places -Filter *.asm -ErrorAction SilentlyContinue).BaseName }
$Source = $Places | ForEach-Object { "$_\$Name.asm" } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Source) { throw "There is no $Name in week $Week." }

# Build it in its own folder, with the libraries that it needs
Push-Location (Split-Path $Source)
try {
    $Code = Get-Content $Source -Raw
    $Raylib = if ($Code -match "extern InitWindow") { "-L$PSScriptRoot\lib", "-lraylib", "-lopengl32", "-lgdi32", "-lwinmm" }
    if ($Code -match '%include "engine.inc"') { & "$PSScriptRoot\engine\build.ps1" $Name }
    else {
        & nasm -f win64 "$Name.asm"
        if ($LASTEXITCODE) { throw "NASM found a mistake." }
        & gcc "$Name.obj" -o "$Name.exe" @Raylib
        if ($LASTEXITCODE) { throw "The linker found a mistake." }
    }
    # A program that asks the keyboard gets its input from the file next to it
    $Input_File = if (-not $Raylib -and $Code -notmatch '%include "engine.inc"' -and (Test-Path "$Name.in")) { " < $Name.in" }
    # Start gdb and go to the beginning of main
    & gdb -q -ex "set disassembly-flavor intel" -ex "break *main" -ex "run$Input_File" -ex "x/i `$rip" ".\$Name.exe"
}
finally { Pop-Location }
