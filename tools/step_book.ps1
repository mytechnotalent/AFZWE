# =============================================================
# FILE: step.ps1
#
# DESCRIPTION:
# Watch a program of the book step by step in gdb.
#
# BRIEF:
# Builds a program of a chapter, or the small program of an
# instruction, and starts gdb. The program stands at the beginning
# of main. Type stepi to run one instruction, and quit to leave.
# Without a name you see all programs of the chapter.
#
#   .\code\step.ps1 1 works
#   .\code\step.ps1 21 shl
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Number of the chapter and name of the program or the instruction
param([Parameter(Mandatory)][int]$Chapter, [string]$Name)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Find gcc and gdb of MSYS2, even if they are not in PATH
$env:PATH += ";C:\msys64\ucrt64\bin;C:\msys64\mingw64\bin"

# Folder of the chapter
$Chapters = Get-Item (Join-Path $PSScriptRoot ("{0:d2}-*" -f $Chapter))
if (-not $Chapters) { throw "There is no chapter $Chapter." }
$Places = "$Chapters\steps", "$Chapters"

# Show the names if none was given
if (-not $Name) { return (Get-ChildItem $Places -Filter *.asm -ErrorAction SilentlyContinue).BaseName }
$Source = $Places | ForEach-Object { "$_\$Name.asm" } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Source) { throw "There is no $Name in $Chapters." }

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
