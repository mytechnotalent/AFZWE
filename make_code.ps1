# =============================================================
# FILE: make_code.ps1
#
# DESCRIPTION:
# Make the folder of the FREE book out of the weeks.
#
# BRIEF:
# The book has one folder for each chapter, for example
# C:\code\12-first-program. This course has one folder for each
# week. The programs are the same. This script copies them to
# C:\code, so that every line of the book works as it is printed.
#
#   .\make_code.ps1
#   .\make_code.ps1 D:\code
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Folder of the book
param([string]$Target = "C:\code")

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Files of the course that are no code
$Notes = "*.md", "*-SLIDES.pdf"
$Pictures = "slides", "img"

# The parts that all chapters share
New-Item -ItemType Directory -Force $Target | Out-Null
foreach ($Name in "engine", "lib", "wads", "72-items") {
    Copy-Item (Join-Path $PSScriptRoot $Name) $Target -Recurse -Force
}

# One folder for each chapter
foreach ($Line in Get-Content (Join-Path $PSScriptRoot "weeks.txt")) {
    $Week, $Chapter = $Line -split " "
    $Files = Get-ChildItem (Join-Path $PSScriptRoot $Week) -Exclude ($Notes + $Pictures)
    if (-not $Files) { continue }
    $Folder = New-Item -ItemType Directory -Force (Join-Path $Target $Chapter)
    $Files | Copy-Item -Destination $Folder -Recurse -Force
}

# The helper of the book
Copy-Item (Join-Path $PSScriptRoot "tools\step_book.ps1") (Join-Path $Target "step.ps1") -Force
Write-Host "Built: $Target" -ForegroundColor Green
