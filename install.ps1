#Requires -Version 5.1
<#
.SYNOPSIS
    Drops a VS Code status-bar workflow into an ESP-Rust project.
.DESCRIPTION
    Adds .vscode/tasks.json + helper PowerShell scripts that give you
    [Port] [MCU] [Build] [Flash] [Flash+Mon] [Monitor] [Clean] buttons
    in the VS Code status bar.

    Run from the root of an existing ESP-Rust project (one generated from
    esp-rs/esp-idf-template), or via:

        iwr https://raw.githubusercontent.com/sande5h/esp-rust-statusbar/main/install.ps1 | iex
.LINK
    https://github.com/sande5h/esp-rust-statusbar
#>

[CmdletBinding()]
param(
    [string]$Repo = 'https://raw.githubusercontent.com/sande5h/esp-rust-statusbar/main',
    [string]$DefaultPort = 'COM3',
    [switch]$SkipExtensions,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

function Write-Step([string]$msg) { Write-Host ">> $msg" -ForegroundColor Cyan }
function Write-Ok  ([string]$msg) { Write-Host "OK $msg" -ForegroundColor Green }
function Write-Warn2([string]$msg) { Write-Host "!! $msg" -ForegroundColor Yellow }
function Die([string]$msg) { Write-Host "XX $msg" -ForegroundColor Red; exit 1 }

# --- 1. Sanity-check: are we in an ESP-Rust project? ---
Write-Step "Validating current directory..."
if (-not (Test-Path Cargo.toml))       { Die "No Cargo.toml in current directory. Run this from your project root." }
if (-not (Test-Path .cargo/config.toml)) { Die "No .cargo/config.toml. This doesn't look like an esp-idf-template project." }

$cargoCfg = Get-Content .cargo/config.toml -Raw
$mcuMatch    = [regex]::Match($cargoCfg, 'MCU\s*=\s*"([^"]+)"')
$targetMatch = [regex]::Match($cargoCfg, 'target\s*=\s*"([^"]+)"')
if (-not $mcuMatch.Success -or -not $targetMatch.Success) {
    Die "Couldn't find MCU or target in .cargo/config.toml. Is this an ESP-Rust project?"
}
$detectedMcu    = $mcuMatch.Groups[1].Value
$detectedTarget = $targetMatch.Groups[1].Value
Write-Ok "Detected MCU=$detectedMcu, target=$detectedTarget"

# --- 2. Warn on long project path ---
$projPath = (Get-Location).Path
if ($projPath.Length -gt 12) {
    Write-Warn2 "Project path is $($projPath.Length) chars long: $projPath"
    Write-Warn2 "ESP-IDF builds on Windows usually require <=~10 chars or builds fail."
    Write-Warn2 "Consider moving to D:\\esp\\<shortname> before building."
}

# --- 3. Refuse to overwrite unless --Force ---
$vscDir = Join-Path $projPath '.vscode'
$files = @('tasks.json', 'set-mcu.ps1', 'flash.ps1')
if (Test-Path $vscDir) {
    foreach ($f in $files) {
        $p = Join-Path $vscDir $f
        if ((Test-Path $p) -and -not $Force) {
            Die "$p already exists. Re-run with -Force to overwrite."
        }
    }
}

# --- 4. Download files ---
Write-Step "Fetching files from $Repo..."
New-Item -ItemType Directory -Force -Path $vscDir | Out-Null

foreach ($f in $files) {
    $url = "$Repo/.vscode/$f"
    $dst = Join-Path $vscDir $f
    try {
        Invoke-WebRequest -Uri $url -OutFile $dst -UseBasicParsing
        Write-Ok "Wrote .vscode/$f"
    } catch {
        Die "Failed to download $url`n$($_.Exception.Message)"
    }
}

# --- 5. Seed port.txt + mcu.txt ---
$portFile = Join-Path $vscDir 'port.txt'
$mcuFile  = Join-Path $vscDir 'mcu.txt'
if (-not (Test-Path $portFile) -or $Force) {
    Set-Content -Path $portFile -Value $DefaultPort -NoNewline
    Write-Ok "Seeded port.txt = $DefaultPort"
}
if (-not (Test-Path $mcuFile) -or $Force) {
    Set-Content -Path $mcuFile -Value $detectedMcu -NoNewline
    Write-Ok "Seeded mcu.txt = $detectedMcu (from .cargo/config.toml)"
}

# --- 6. Offer to install required VS Code extensions ---
if (-not $SkipExtensions) {
    if (Get-Command code -ErrorAction SilentlyContinue) {
        Write-Step "Installing required VS Code extensions..."
        $extensions = @('actboy168.tasks', 'augustocdias.tasks-shell-input')
        $installed  = (& code --list-extensions 2>$null)
        foreach ($ext in $extensions) {
            if ($installed -contains $ext) {
                Write-Ok "$ext already installed"
            } else {
                & code --install-extension $ext | Out-Null
                Write-Ok "Installed $ext"
            }
        }
    } else {
        Write-Warn2 "'code' command not found on PATH. Skipping extension install."
        Write-Warn2 "Install manually: actboy168.tasks, augustocdias.tasks-shell-input"
    }
}

Write-Host ""
Write-Ok "Done!"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Open this folder in VS Code: code ." -ForegroundColor Gray
Write-Host "  2. Reload window if it's already open (Ctrl+Shift+P -> Developer: Reload Window)" -ForegroundColor Gray
Write-Host "  3. Status bar shows: [Port] [MCU] [Build] [Flash] [Flash+Mon] [Monitor] [Clean]" -ForegroundColor Gray
Write-Host "  4. Click [Port] first to pick your serial port." -ForegroundColor Gray
