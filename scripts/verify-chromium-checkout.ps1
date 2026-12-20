[CmdletBinding()]
param(
    [string]$SourceDir = (Join-Path $env:USERPROFILE "OrionChromium\chromium\src"),
    [string]$ExpectedRevision = "f26d35916422bec2c3e3f8447eb6ecd068c43095"
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$SourceDir = [IO.Path]::GetFullPath($SourceDir)
if (-not (Test-Path (Join-Path $SourceDir ".git"))) { throw "Chromium git checkout not found: $SourceDir" }
$actual = (git -C $SourceDir rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) { throw "Unable to read Chromium HEAD." }
if ($actual -ne $ExpectedRevision) {
    throw "Wrong Chromium revision. Expected $ExpectedRevision; found $actual. Do not build an unpinned checkout."
}
$versionFile = Join-Path $SourceDir "chrome\VERSION"
if (-not (Test-Path $versionFile)) { throw "chrome\VERSION is missing." }
$version = Get-Content $versionFile -Raw
Write-Host "Verified Chromium $version at $actual"
