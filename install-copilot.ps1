<#
.SYNOPSIS
    Automated installer for GitHub Copilot CLI (copilot) on Windows.

.DESCRIPTION
    Supports Windows 10, Windows 11, and Windows Server 2016/2019/2022+
    on both AMD64 (x64) and ARM64 architectures, under Windows PowerShell 5.1 and PowerShell 7+.
    Installs via WinGet (GitHub.Copilot) by default, with npm (@github/copilot) fallback.

.PARAMETER Force
    Reinstall/upgrade even if copilot is already installed.

.PARAMETER Prerelease
    Install the prerelease version (GitHub.Copilot.Prerelease or @github/copilot@prerelease).

.PARAMETER UseNpm
    Install via npm (@github/copilot) instead of WinGet (requires Node.js 22+).

.PARAMETER Menu
    Launch interactive menu to choose installation mode.

.PARAMETER Help
    Show this help message.

.EXAMPLE
    .\install-copilot.ps1
    .\install-copilot.ps1 -Prerelease
    .\install-copilot.ps1 -UseNpm -Force
#>

[CmdletBinding()]
param(
    [switch]$Force,

    [switch]$Prerelease,

    [switch]$UseNpm,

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
        "install-copilot.ps1"
    }
    @"
Automated installer for GitHub Copilot CLI (copilot) on Windows.

Usage: .\$scriptName [options]

Options:
  -Force           Reinstall/upgrade even if copilot is already installed
  -Prerelease      Install the prerelease version
  -UseNpm          Install via npm (@github/copilot) instead of WinGet
  -Menu, -m        Launch interactive menu to choose installation mode
  -Help, -h        Show this help message

Examples:
  .\$scriptName
  .\$scriptName -Prerelease
  .\$scriptName -UseNpm -Force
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
}

function Refresh-SessionPath {
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $combined = @($machinePath, $userPath) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $env:Path = ($combined -join ';')
}

function Install-CopilotWithWinget {
    $packageId = if ($Prerelease) { "GitHub.Copilot.Prerelease" } else { "GitHub.Copilot" }
    Write-Info "Installing GitHub Copilot CLI via WinGet ($packageId)..."

    $wingetArgs = @(
        "install",
        "--id", $packageId,
        "--exact",
        "--accept-package-agreements",
        "--accept-source-agreements"
    )
    if ($Force) {
        $wingetArgs += "--force"
    }

    & winget @wingetArgs
    if ($LASTEXITCODE -ne 0) {
        throw "WinGet exited with code $LASTEXITCODE."
    }

    Write-Success "GitHub Copilot CLI installed via WinGet ($packageId)."
}

function Install-CopilotWithNpm {
    $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
    if (-not $npmCmd) {
        Write-Err "Neither WinGet nor npm was found."
        Write-Err "Please install App Installer (WinGet) from Microsoft Store or Node.js 22+ (https://nodejs.org/)."
        exit 1
    }

    $pkg = if ($Prerelease) { "@github/copilot@prerelease" } else { "@github/copilot" }
    Write-Info "Installing GitHub Copilot CLI via npm ($pkg)..."

    & npm install -g $pkg
    if ($LASTEXITCODE -ne 0) {
        throw "npm exited with code $LASTEXITCODE."
    }

    Write-Success "GitHub Copilot CLI installed via npm ($pkg)."
}

function Install-Copilot {
    $existing = Get-Command copilot -ErrorAction SilentlyContinue
    if ($existing -and -not $Force) {
        Write-Info "'copilot' is already installed at $($existing.Source). Use -Force to reinstall/upgrade."
        return
    }

    if ($UseNpm) {
        Install-CopilotWithNpm
        return
    }

    $wingetCmd = Get-Command winget -ErrorAction SilentlyContinue
    if ($wingetCmd) {
        Install-CopilotWithWinget
    } else {
        Write-Warn "WinGet is not available on this system. Falling back to npm..."
        Install-CopilotWithNpm
    }
}

function Test-Installation {
    Refresh-SessionPath

    $copilotCmd = Get-Command copilot -ErrorAction SilentlyContinue
    if (-not $copilotCmd) {
        Write-Warn "'copilot' was installed, but is not yet in this session's PATH. Please open a new terminal."
        return
    }

    try {
        $ver = & $copilotCmd.Source --version 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Err "Verification failed for $($copilotCmd.Source) (exit code $LASTEXITCODE)."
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
    Write-Host "=== Installer GitHub Copilot CLI (copilot) - Windows ===" -ForegroundColor Cyan
    Write-Host "Pilih mode instalasi:"
    Write-Host "  1) Install via WinGet (GitHub.Copilot) [Default]"
    Write-Host "  2) Install Prerelease via WinGet (GitHub.Copilot.Prerelease)"
    Write-Host "  3) Force Reinstall / Update via WinGet"
    Write-Host "  4) Install via npm (@github/copilot, butuh Node.js 22+)"
    Write-Host "  5) Install Prerelease via npm (@github/copilot@prerelease)"
    Write-Host "  0) Keluar"
    Write-Host ""

    $choice = Read-Host "Masukkan pilihan [1-5, 0 untuk keluar]"
    switch ($choice) {
        { $_ -eq "1" -or $_ -eq "" } {
            # Default settings
        }
        "2" {
            $script:Prerelease = $true
        }
        "3" {
            $script:Force = $true
        }
        "4" {
            $script:UseNpm = $true
        }
        "5" {
            $script:UseNpm = $true
            $script:Prerelease = $true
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
Install-Copilot
Test-Installation

Write-Host ""
Write-Success "All done! Run 'copilot' and use '/login' to authenticate."
