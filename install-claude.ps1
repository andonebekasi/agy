<#
.SYNOPSIS
    Automated installer for Claude Code CLI (claude) on Windows.

.DESCRIPTION
    Supports Windows 10, Windows 11, and Windows Server 2016/2019/2022+
    on both AMD64 (x64) and ARM64 architectures, under Windows PowerShell 5.1 and PowerShell 7+.

.PARAMETER Channel
    Release channel or specific version: 'stable', 'latest', or 'X.Y.Z'. Defaults to 'stable'.

.PARAMETER Force
    Reinstall/update even if claude is already installed.

.PARAMETER NoPath
    Do not modify the User PATH environment variable.

.PARAMETER Menu
    Launch interactive menu to choose installation mode.

.PARAMETER Help
    Show this help message.

.EXAMPLE
    .\install-claude.ps1
    .\install-claude.ps1 -Channel latest -Force
    .\install-claude.ps1 -Menu
#>

[CmdletBinding()]
param(
    [Alias("c")]
    [string]$Channel = "stable",

    [switch]$Force,

    [switch]$NoPath,

    [Alias("m")]
    [switch]$Menu,

    [Alias("h")]
    [switch]$Help
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if ($ExecutionContext.SessionState.LanguageMode -ne 'ConstrainedLanguage') {
    try {
        $protocols = [Net.SecurityProtocolType]::Tls12
        if ([Enum]::GetNames([Net.SecurityProtocolType]) -contains 'Tls13') {
            $protocols = $protocols -bor [Net.SecurityProtocolType]::Tls13
        }
        [Net.ServicePointManager]::SecurityProtocol = $protocols
    } catch {
        # Ignore if TLS 1.2+ is already enforced by OS policy
    }
}

$OfficialInstallerUrl = "https://claude.ai/install.ps1"

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[OK]   $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Write-Err {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Show-Usage {
    $scriptName = if (-not [string]::IsNullOrEmpty($PSCommandPath)) {
        Split-Path -Leaf $PSCommandPath
    } else {
        "install-claude.ps1"
    }
    @"
Automated installer for Claude Code CLI (claude) on Windows.

Usage: .\$scriptName [options]

Options:
  -Channel, -c <val>  Release channel or version: stable, latest, or X.Y.Z (default: stable)
  -Force              Reinstall/update even if claude is already installed
  -NoPath             Do not modify User PATH environment variable
  -Menu, -m           Launch interactive menu to choose installation mode
  -Help, -h           Show this help message

Examples:
  .\$scriptName
  .\$scriptName -Channel latest -Force
  .\$scriptName -Menu
"@ | Write-Host
}

function Test-Environment {
    Write-Info "Checking Windows environment compatibility..."

    $isWin = ($env:OS -eq 'Windows_NT') -or ($PSVersionTable.PSVersion.Major -ge 6 -and $IsWindows)
    if (-not $isWin) {
        Write-Err "This script is intended for Windows. Detected non-Windows OS."
        exit 1
    }

    $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    switch ($arch) {
        "AMD64" { $archLabel = "x64 (AMD64)" }
        "ARM64" { $archLabel = "ARM64" }
        default {
            Write-Err "Unsupported CPU architecture: $arch (requires 64-bit AMD64 or ARM64)."
            exit 1
        }
    }

    $psVer = $PSVersionTable.PSVersion.ToString()
    Write-Success "Compatible Windows environment detected ($archLabel, PowerShell $psVer)."

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Warn "Git for Windows was not detected in PATH. Claude Code CLI on Windows recommends Git for Windows (Git Bash)."
    }
}

function Install-Claude {
    $localBin = Join-Path $env:USERPROFILE ".local\bin\claude.exe"
    $existing = Get-Command claude -ErrorAction SilentlyContinue
    if (-not $existing -and (Test-Path $localBin)) {
        $existing = Get-Item $localBin
    }

    if ($existing -and -not $Force) {
        $existingPath = if ($existing.PSObject.Properties['Source']) { $existing.Source } else { $existing.FullName }
        Write-Info "'claude' is already installed at $existingPath. Use -Force to reinstall/update."
        return
    }

    $tmpScript = Join-Path $env:TEMP ("claude-install-" + [Guid]::NewGuid().ToString("N") + ".ps1")
    try {
        Write-Info "Downloading official Claude Code CLI installer..."
        $ProgressPreference = 'SilentlyContinue'
        $iwrParams = @{
            Uri     = $OfficialInstallerUrl
            OutFile = $tmpScript
        }
        if ($PSVersionTable.PSVersion.Major -lt 6) {
            $iwrParams["UseBasicParsing"] = $true
        }
        Invoke-WebRequest @iwrParams

        Write-Info "Running official installer (channel: $Channel)..."
        if ([string]::IsNullOrWhiteSpace($Channel) -or $Channel -eq "stable") {
            & $tmpScript
        } else {
            & $tmpScript $Channel
        }
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            throw "Official installer exited with code $LASTEXITCODE."
        }
    } finally {
        if (Test-Path $tmpScript) {
            Remove-Item -Path $tmpScript -Force -ErrorAction SilentlyContinue
        }
    }

    Write-Success "Claude Code CLI installed."
}

function Ensure-Path {
    if ($NoPath) {
        return
    }

    $targetDir = Join-Path $env:USERPROFILE ".local\bin"
    if (-not (Test-Path $targetDir)) {
        return
    }

    $normalizedTarget = $targetDir.TrimEnd('\')
    $currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($null -eq $currentUserPath) { $currentUserPath = "" }

    $entries = $currentUserPath -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $alreadyInScope = $false
    foreach ($entry in $entries) {
        if ($entry.TrimEnd('\') -ieq $normalizedTarget) {
            $alreadyInScope = $true
            break
        }
    }

    if (-not $alreadyInScope) {
        $newPath = if ([string]::IsNullOrWhiteSpace($currentUserPath)) {
            $normalizedTarget
        } else {
            ($currentUserPath.TrimEnd(';') + ";" + $normalizedTarget)
        }
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
        Write-Info "Added $normalizedTarget to User PATH."
    }

    $sessionEntries = $env:Path -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $inSession = $false
    foreach ($entry in $sessionEntries) {
        if ($entry.TrimEnd('\') -ieq $normalizedTarget) {
            $inSession = $true
            break
        }
    }
    if (-not $inSession) {
        $env:Path = "$normalizedTarget;$env:Path"
    }
}

function Test-Installation {
    $claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
    $claudePath = if ($claudeCmd) {
        $claudeCmd.Source
    } else {
        Join-Path $env:USERPROFILE ".local\bin\claude.exe"
    }

    if (-not (Test-Path $claudePath)) {
        Write-Warn "'claude' binary was not found at $claudePath. Open a new terminal and run 'claude --version'."
        return
    }

    try {
        $ver = & $claudePath --version 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Err "Verification failed for $claudePath (exit code $LASTEXITCODE)."
            exit 1
        }
        Write-Success "Verification passed: $ver"
    } catch {
        Write-Err "Installation verification failed: $_"
        exit 1
    }
}

function Show-InteractiveMenu {
    Write-Host ""
    Write-Host "=== Installer Claude Code CLI (claude) - Windows ===" -ForegroundColor Cyan
    Write-Host "Pilih mode instalasi:"
    Write-Host "  1) Install Stable [Default]"
    Write-Host "  2) Install Latest"
    Write-Host "  3) Force Reinstall / Update (Stable)"
    Write-Host "  4) Force Reinstall / Update (Latest)"
    Write-Host "  5) Install versi spesifik (contoh: 2.1.0)"
    Write-Host "  0) Keluar"
    Write-Host ""

    $choice = Read-Host "Masukkan pilihan [1-5, 0 untuk keluar]"
    switch ($choice) {
        { $_ -eq "1" -or $_ -eq "" } {
            $script:Channel = "stable"
        }
        "2" {
            $script:Channel = "latest"
        }
        "3" {
            $script:Channel = "stable"
            $script:Force = $true
        }
        "4" {
            $script:Channel = "latest"
            $script:Force = $true
        }
        "5" {
            $customVer = Read-Host "Masukkan versi target"
            if ([string]::IsNullOrWhiteSpace($customVer)) {
                Write-Err "Versi tidak boleh kosong."
                exit 1
            }
            $script:Channel = $customVer
            $script:Force = $true
        }
        "0" {
            Write-Info "Instalasi dibatalkan."
            exit 0
        }
        default {
            Write-Err "Pilihan tidak valid: $choice"
            exit 1
        }
    }
}

# --- Main ---
if ($Help) {
    Show-Usage
    exit 0
}

if ($Menu) {
    Show-InteractiveMenu
}

Test-Environment
Install-Claude
Ensure-Path
Test-Installation

Write-Host ""
Write-Success "All done! Run 'claude' in your project directory to get started."
