[CmdletBinding()]
param(
    [string]$Workspace = (Join-Path $env:USERPROFILE "OrionChromium"),
    [switch]$SkipFetch
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' was not found. Install Git and add it to PATH, then retry."
    }
}

Require-Command "git"

$Workspace = [IO.Path]::GetFullPath($Workspace)
$DepotTools = Join-Path $Workspace "depot_tools"
$ChromiumSrc = Join-Path $Workspace "chromium" "src"

New-Item -ItemType Directory -Force -Path $Workspace | Out-Null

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
    if (Test-Path $ChromiumSrc) {
        throw "Chromium source already exists at '$ChromiumSrc'. Use gclient sync there; this script will not overwrite it."
    }

    Write-Warning "Chromium checkout is very large and can require tens of GB for source and substantially more for build output. Check free disk space before continuing."
    Write-Warning "A full Windows build also requires Visual Studio C++ build tools and the Windows 10/11 SDK."
    $answer = Read-Host "Type CHECKOUT to begin the Chromium source checkout"
    if ($answer -cne "CHECKOUT") {
        Write-Host "Cancelled. depot_tools is ready; no Chromium source was downloaded."
        exit 0
    }

    Push-Location $Workspace
    try {
        fetch chromium
        if ($LASTEXITCODE -ne 0) { throw "fetch chromium failed (exit $LASTEXITCODE)." }
    } finally {
        Pop-Location
    }
}

Write-Host "Bootstrap step finished."
Write-Host "depot_tools: $DepotTools"
if (Test-Path $ChromiumSrc) { Write-Host "Chromium source: $ChromiumSrc" }
