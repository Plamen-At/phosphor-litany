# Clone or update phosphor-litany into D:\Aniventure\Project\repo
# Usage:
#   powershell -ExecutionPolicy Bypass -File setup_repo.ps1
#   powershell -ExecutionPolicy Bypass -File setup_repo.ps1 -RunBuilder

param(
    [string]$TargetDir = 'D:\Aniventure\Project\repo',
    [string]$RepoUrl = 'https://github.com/Plamen-At/phosphor-litany.git',
    [string]$Branch = 'cursor/retro-terminal-launcher-a1be',
    [switch]$RunBuilder
)

$ErrorActionPreference = 'Stop'

$ParentDir = Split-Path -Parent $TargetDir
if (-not (Test-Path $ParentDir)) {
    New-Item -ItemType Directory -Force -Path $ParentDir | Out-Null
    Write-Host "Created: $ParentDir"
}

function Ensure-Git {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw 'Git is not installed or not on PATH. Install Git for Windows first.'
    }
}

Ensure-Git

if (Test-Path (Join-Path $TargetDir '.git')) {
    Write-Host "Updating existing repo at: $TargetDir"
    Push-Location $TargetDir
    try {
        git fetch origin
        git checkout $Branch
        git pull origin $Branch
    } finally {
        Pop-Location
    }
} else {
    if (Test-Path $TargetDir) {
        throw "Target exists but is not a git repo: $TargetDir`nRemove or rename it, then rerun."
    }
    Write-Host "Cloning $RepoUrl ($Branch) to $TargetDir"
    git clone --branch $Branch --single-branch $RepoUrl $TargetDir
}

Write-Host ''
Write-Host 'Repo ready at:'
Write-Host "  $TargetDir"
Write-Host ''
Write-Host 'Expected layout:'
Write-Host '  D:\Aniventure\Project\          <- your .aep project files'
Write-Host '  D:\Aniventure\Project\repo\     <- this repo (scripts + scene text)'
Write-Host ''
Write-Host 'Run the retro terminal builder:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$TargetDir\run_retro_terminal.ps1`""

if ($RunBuilder) {
    Write-Host ''
    Write-Host 'Starting retro terminal builder...'
    & (Join-Path $TargetDir 'run_retro_terminal.ps1')
}
