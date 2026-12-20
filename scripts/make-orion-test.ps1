[CmdletBinding()]
param(
    [string]$Workspace = (Join-Path $env:USERPROFILE "OrionChromium"),
    [int]$Jobs = 2
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Workspace = [IO.Path]::GetFullPath($Workspace)
$SourceDir = Join-Path $Workspace "chromium\src"
$RepoRoot = Split-Path $PSScriptRoot -Parent
$bootstrap = Join-Path $PSScriptRoot "bootstrap-chromium.ps1"
$build = Join-Path $PSScriptRoot "build-chromium.ps1"
if (Test-Path -LiteralPath $SourceDir) {
    Write-Host "Existing Chromium checkout found. Updating depot_tools without replacing the source tree."
    & $bootstrap -Workspace $Workspace -SkipFetch
} else {
    Write-Host "No Chromium checkout found. The bootstrap step will ask for CHECKOUT confirmation."
    & $bootstrap -Workspace $Workspace
}
if (-not (Test-Path -LiteralPath (Join-Path $SourceDir "chrome\BUILD.gn"))) {
    throw "Chromium source checkout is not available. No build or archive was started."
}
& $build -SourceDir $SourceDir -Configuration Release -Jobs $Jobs
if ($LASTEXITCODE -ne 0) { throw "Orion build/package step failed." }
$archive = Join-Path $RepoRoot "dist"
Write-Host "If all steps succeeded, the test ZIP and SHA-256 file are in: $archive"
