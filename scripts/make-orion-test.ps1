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
$driveLetter = [IO.Path]::GetPathRoot($Workspace).Substring(0,1)
$workspaceDrive = Get-PSDrive -Name $driveLetter
if ($workspaceDrive.Free -lt 100GB) {
    throw "At least 100 GB of free space is required on drive $driveLetter for the complete source and build workflow. Available: $([math]::Round($workspaceDrive.Free / 1GB, 1)) GB. No download was started."
}
$programFilesX86 = [Environment]::GetFolderPath([Environment+SpecialFolder]::ProgramFilesX86)
$vswhere = Join-Path $programFilesX86 "Microsoft Visual Studio\Installer\vswhere.exe"
if (-not (Test-Path -LiteralPath $vswhere)) {
    $vswhereCommand = Get-Command vswhere.exe -ErrorAction SilentlyContinue
    if ($null -ne $vswhereCommand) { $vswhere = $vswhereCommand.Source }
}
if ([string]::IsNullOrWhiteSpace($vswhere) -or -not (Test-Path -LiteralPath $vswhere)) {
    throw "Visual Studio 2022 Build Tools with the Desktop development with C++ workload are required. Install the free Visual Studio Community/Build Tools first. No Chromium download was started."
}
$vsPath = & $vswhere -latest -products "*" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace(($vsPath | Select-Object -First 1))) {
    throw "The MSVC x64/x86 C++ toolset was not found. Add the Desktop development with C++ workload in Visual Studio Installer. No Chromium download was started."
}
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
