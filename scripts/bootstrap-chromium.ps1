[CmdletBinding()]
param(
    [string]$Workspace = (Join-Path $env:USERPROFILE "OrionChromium"),
    [switch]$SkipFetch,
    [string]$Revision = "f26d35916422bec2c3e3f8447eb6ecd068c43095"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' was not found. Install Git and add it to PATH, then retry."
    }
}

Require-Command "git"
if ([string]::IsNullOrWhiteSpace($Revision)) { throw "A pinned Chromium revision is required." }

$Workspace = [IO.Path]::GetFullPath($Workspace)
$DepotTools = Join-Path $Workspace "depot_tools"
$ChromiumSrc = Join-Path $Workspace "chromium" "src"

New-Item -ItemType Directory -Force -Path $Workspace | Out-Null
$ChromiumRoot = Split-Path $ChromiumSrc -Parent
New-Item -ItemType Directory -Force -Path $ChromiumRoot | Out-Null

if (-not (Test-Path (Join-Path $DepotTools ".git"))) {
    Write-Host "Cloning depot_tools into $DepotTools"
    git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git $DepotTools
    if ($LASTEXITCODE -ne 0) { throw "Could not clone depot_tools (exit $LASTEXITCODE)." }
} else {
    Write-Host "Updating depot_tools"
    git -C $DepotTools pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw "Could not update depot_tools (exit $LASTEXITCODE)." }
}

$env:PATH = "$DepotTools;$env:PATH"
$env:DEPOT_TOOLS_WIN_TOOLCHAIN = "0"

if (-not $SkipFetch) {
    $driveLetter = [IO.Path]::GetPathRoot($Workspace).Substring(0,1)
    $workspaceDrive = Get-PSDrive -Name $driveLetter
    if ($workspaceDrive.Free -lt 50GB) {
        throw "At least 50 GB of free space is required on drive $driveLetter before downloading Chromium sources. Available: $([math]::Round($workspaceDrive.Free / 1GB, 1)) GB."
    }
    if (Test-Path $ChromiumSrc) {
        throw "Chromium source already exists at '$ChromiumSrc'. Use gclient sync there; this script will not overwrite it."
    }

    Write-Warning "Pinned Chromium revision: $Revision"
    Write-Warning "Chromium checkout is very large and can require tens of GB for source and substantially more for build output. Check free disk space before continuing."
    Write-Warning "A full Windows build also requires Visual Studio C++ build tools and the Windows 10/11 SDK."
    $answer = Read-Host "Type CHECKOUT to download Chromium sources"
    if ($answer -cne "CHECKOUT") {
        Write-Host "Cancelled. depot_tools is ready; no Chromium source was downloaded."
        exit 0
    }

    Push-Location $ChromiumRoot
    try {
        fetch chromium --nohooks
        if ($LASTEXITCODE -ne 0) { throw "fetch chromium failed (exit $LASTEXITCODE)." }

        Push-Location $ChromiumSrc
        try {
            gclient sync --revision "src@$Revision"
            if ($LASTEXITCODE -ne 0) { throw "gclient sync to pinned revision failed (exit $LASTEXITCODE)." }
            $actual = (git rev-parse HEAD).Trim()
            if ($LASTEXITCODE -ne 0 -or $actual -ne $Revision) {
                throw "Pinned revision verification failed. Expected $Revision; got $actual."
            }
        } finally {
            Pop-Location
        }
    } finally {
        Pop-Location
    }
}

Write-Host "Bootstrap step finished."
Write-Host "depot_tools: $DepotTools"
if (Test-Path $ChromiumSrc) {
    Write-Host "Chromium source: $ChromiumSrc"
    $actual = (git -C $ChromiumSrc rev-parse HEAD).Trim()
    Write-Host "Chromium revision: $actual"
}
