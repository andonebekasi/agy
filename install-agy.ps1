<#
.SYNOPSIS
    Automated installer for Google Antigravity CLI (agy / gemini) on Windows.

.DESCRIPTION
    Supports all modern Windows versions (Windows 10, Windows 11, Windows Server 2016/2019/2022+)
    on both AMD64 (x64) and ARM64 architectures, under Windows PowerShell 5.1 and PowerShell 7+.

.PARAMETER Dir
    Custom installation directory. Defaults to "$env:LOCALAPPDATA\agy\bin".

.PARAMETER System
    Install system-wide to "$env:ProgramFiles\Antigravity\bin" (requires Administrator).

.PARAMETER Force
    Reinstall even if agy.exe is already installed.

.PARAMETER NoGemini
    Do not create the 'gemini.exe' alias/link pointing to 'agy.exe'.

.PARAMETER NoPath
    Do not modify the User or Machine PATH environment variable.

.PARAMETER Help
    Show this help message.

.EXAMPLE
    .\install-agy.ps1
    .\install-agy.ps1 -System -Force
    .\install-agy.ps1 -Dir "C:\Tools\agy"
#>

[CmdletBinding()]
param(
    [Alias("d")]
    [string]$Dir = "",

    [switch]$System,

    [switch]$Force,

    [switch]$NoGemini,

    [switch]$NoPath,

    [Alias("h")]
    [switch]$Help
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# Ensure TLS 1.2+ for older Windows / PowerShell 5.1 environments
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

$OfficialInstallerUrl = "https://antigravity.google/cli/install.ps1"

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
    $scriptName = Split-Path -Leaf $PSCommandPath
    if ([string]::IsNullOrEmpty($scriptName)) { $scriptName = "install-agy.ps1" }
    @"
Automated installer for Google Antigravity CLI (agy / gemini) on Windows.

Usage: .\$scriptName [options]

Options:
  -Dir, -d <path>  Custom installation directory (default: %LOCALAPPDATA%\agy\bin)
  -System          Install system-wide to %ProgramFiles%\Antigravity\bin (requires Admin)
  -Force           Reinstall even if agy.exe is already installed
  -NoGemini        Do not create the 'gemini.exe' link/copy alongside 'agy.exe'
  -NoPath          Do not modify User/Machine PATH environment variable
  -Help, -h        Show this help message

Examples:
  .\$scriptName
  .\$scriptName -System -Force
  .\$scriptName -Dir "C:\Tools\agy"
"@ | Write-Host
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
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

    if ($System -and -not (Test-IsAdministrator)) {
        Write-Err "Administrator privileges are required for -System installation."
        Write-Err "Please re-open PowerShell as Administrator and run this script again."
        exit 1
    }

    $psVer = $PSVersionTable.PSVersion.ToString()
    Write-Success "Compatible Windows environment detected ($archLabel, PowerShell $psVer)."
}

function Resolve-TargetDir {
    if (-not [string]::IsNullOrWhiteSpace($Dir)) {
        return $Dir
    }
    if ($System) {
        return (Join-Path $env:ProgramFiles "Antigravity\bin")
    }
    return (Join-Path $env:LOCALAPPDATA "agy\bin")
}

function Install-Agy {
    param([string]$TargetDir)

    $binaryPath = Join-Path $TargetDir "agy.exe"

    if (Test-Path $binaryPath) {
        if ($Force) {
            Write-Info "Removing existing binary at $binaryPath (-Force)..."
            Remove-Item -Path $binaryPath -Force
        } else {
            Write-Info "'agy.exe' is already installed at $binaryPath. Use -Force to reinstall."
            return
        }
    }

    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }

    $tmpScript = Join-Path $env:TEMP ("agy-install-" + [Guid]::NewGuid().ToString("N") + ".ps1")
    try {
        Write-Info "Downloading official Antigravity CLI installer..."
        $ProgressPreference = 'SilentlyContinue'
        $iwrParams = @{
            Uri     = $OfficialInstallerUrl
            OutFile = $tmpScript
        }
        # -UseBasicParsing is required on PowerShell 5.1 (especially Windows Server Core)
        if ($PSVersionTable.PSVersion.Major -lt 6) {
            $iwrParams["UseBasicParsing"] = $true
        }
        Invoke-WebRequest @iwrParams

        $installerArgs = @("--dir", $TargetDir)
        if ($NoPath) {
            $installerArgs += "--skip-path"
        }

        Write-Info "Running official installer (target: $TargetDir)..."
        & $tmpScript @installerArgs
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            throw "Official installer exited with code $LASTEXITCODE."
        }
    } finally {
        if (Test-Path $tmpScript) {
            Remove-Item -Path $tmpScript -Force -ErrorAction SilentlyContinue
        }
    }

    if (-not (Test-Path $binaryPath)) {
        Write-Err "Installation failed: $binaryPath was not created."
        exit 1
    }

    Write-Success "Antigravity CLI installed to $binaryPath."
}

function Set-GeminiAlias {
    param([string]$TargetDir)

    if ($NoGemini) {
        return
    }

    $agyPath = Join-Path $TargetDir "agy.exe"
    $geminiPath = Join-Path $TargetDir "gemini.exe"

    if (-not (Test-Path $agyPath)) {
        Write-Warn "Skipping 'gemini.exe': $agyPath not found."
        return
    }

    if (Test-Path $geminiPath) {
        if ($Force) {
            Remove-Item -Path $geminiPath -Force
        } else {
            Write-Info "'gemini.exe' already exists at $geminiPath."
            return
        }
    }

    # Prefer NTFS hardlink (works without Admin and stays in sync on self-update);
    # fall back to Copy-Item if hardlinks are unsupported on the target filesystem.
    try {
        New-Item -ItemType HardLink -Path $geminiPath -Target $agyPath -ErrorAction Stop | Out-Null
        Write-Success "Created hardlink: $geminiPath -> $agyPath"
    } catch {
        Copy-Item -Path $agyPath -Destination $geminiPath -Force
        Unblock-File -Path $geminiPath -ErrorAction SilentlyContinue
        Write-Success "Created copy: $geminiPath (from $agyPath)"
    }
}

function Ensure-Path {
    param([string]$TargetDir)

    if ($NoPath) {
        return
    }

    $normalizedTarget = $TargetDir.TrimEnd('\')
    $scope = if ($System) { "Machine" } else { "User" }

    $currentScopePath = [Environment]::GetEnvironmentVariable("Path", $scope)
    if ($null -eq $currentScopePath) { $currentScopePath = "" }

    $entries = $currentScopePath -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $alreadyInScope = $false
    foreach ($entry in $entries) {
        if ($entry.TrimEnd('\') -ieq $normalizedTarget) {
            $alreadyInScope = $true
            break
        }
    }

    if (-not $alreadyInScope) {
        $newScopePath = if ([string]::IsNullOrWhiteSpace($currentScopePath)) {
            $normalizedTarget
        } else {
            ($currentScopePath.TrimEnd(';') + ";" + $normalizedTarget)
        }
        [Environment]::SetEnvironmentVariable("Path", $newScopePath, $scope)
        Write-Info "Added $normalizedTarget to $scope PATH."
    }

    # Also update current PowerShell session PATH so agy/gemini work immediately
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
    param([string]$TargetDir)

    $agyPath = Join-Path $TargetDir "agy.exe"
    try {
        $ver = & $agyPath --version 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Err "Verification failed for $agyPath (exit code $LASTEXITCODE)."
            exit 1
        }
        Write-Success "Verification passed: $ver"
    } catch {
        Write-Err "Installation verification failed: $_"
        exit 1
    }
}

# --- Main ---
if ($Help) {
    Show-Usage
    exit 0
}

Test-Environment
$targetDir = Resolve-TargetDir
Install-Agy -TargetDir $targetDir
Set-GeminiAlias -TargetDir $targetDir
Ensure-Path -TargetDir $targetDir
Test-Installation -TargetDir $targetDir

Write-Host ""
Write-Success "All done! Run 'agy' or 'gemini' to get started."
