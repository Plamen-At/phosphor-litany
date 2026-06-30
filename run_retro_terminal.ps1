# Open your AE project (if needed) and run build_retro_terminal.jsx in one step.
# Expected local layout:
#   D:\Aniventure\Project\          <- .aep files
#   D:\Aniventure\Project\repo\     <- this script
#
# First-time setup:
#   powershell -ExecutionPolicy Bypass -File D:\Aniventure\Project\repo\setup_repo.ps1
#
# Usage:
#   cd D:\Aniventure\Project\repo
#   powershell -ExecutionPolicy Bypass -File run_retro_terminal.ps1

param(
    [string]$ProjectPath = "",
    [string]$ProjectFolder = "D:\Aniventure\Project",
    [string]$AfterEffectsPath = ""
)

$ErrorActionPreference = 'Stop'

$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Launcher = Join-Path $ProjectDir 'run_retro_terminal.jsx'

if (-not (Test-Path $Launcher)) {
    throw "Launcher not found: $Launcher"
}

if (-not $AfterEffectsPath) {
    foreach ($year in 2026, 2025, 2024, 2023, 2022) {
        $candidate = "C:\Program Files\Adobe\Adobe After Effects $year\Support Files\AfterFX.exe"
        if (Test-Path $candidate) {
            $AfterEffectsPath = $candidate
            break
        }
    }
}

if (-not $AfterEffectsPath -or -not (Test-Path $AfterEffectsPath)) {
    throw "AfterFX.exe not found. Install After Effects or pass -AfterEffectsPath."
}

if (-not $ProjectPath) {
    $searchRoots = @(
        $ProjectFolder,
        (Join-Path $ProjectDir '..'),
        $ProjectDir
    )

    $candidates = @()
    foreach ($root in $searchRoots) {
        if (Test-Path $root) {
            if ((Get-Item $root) -is [System.IO.DirectoryInfo]) {
                $candidates += Get-ChildItem -Path $root -Filter '*.aep' -File -ErrorAction SilentlyContinue
            } elseif ($root -like '*.aep') {
                $candidates += Get-Item $root
            }
        }
    }

    $latest = $candidates | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($latest) {
        $ProjectPath = $latest.FullName
    }
}

$args = @()
if ($ProjectPath) {
    if (-not (Test-Path $ProjectPath)) {
        throw "Project file not found: $ProjectPath"
    }
    $args += $ProjectPath
    Write-Host "Opening project: $ProjectPath"
}

$args += '-r'
$args += $Launcher

Write-Host "Launching After Effects: $AfterEffectsPath"
& $AfterEffectsPath @args
