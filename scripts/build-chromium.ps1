[CmdletBinding()]
param(
    [string]$SourceDir = (Join-Path $env:USERPROFILE "OrionChromium\chromium\src"),
    [ValidateSet("Debug","Release")]
    [string]$Configuration = "Release",
    [int]$Jobs = 2,
    [switch]$NoPackage
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$SourceDir = [IO.Path]::GetFullPath($SourceDir)
$DepotTools = Join-Path (Split-Path (Split-Path $SourceDir -Parent) -Parent) "depot_tools"

if (-not (Test-Path (Join-Path $SourceDir "chrome\BUILD.gn"))) {
    throw "Chromium source tree not found at '$SourceDir'. Run scripts/bootstrap-chromium.ps1 first."
}
if (-not (Test-Path (Join-Path $DepotTools "autoninja.bat"))) {
    throw "depot_tools not found at '$DepotTools'. Run scripts/bootstrap-chromium.ps1 first."
}

$RepoRoot = Split-Path $PSScriptRoot -Parent
$driveLetter = [IO.Path]::GetPathRoot($SourceDir).Substring(0,1)
$sourceDrive = Get-PSDrive -Name $driveLetter
if ($sourceDrive.Free -lt 100GB) {
    throw "At least 100 GB of free space is required on drive $driveLetter before compiling Chromium. Available: $([math]::Round($sourceDrive.Free / 1GB, 1)) GB."
}
& (Join-Path $PSScriptRoot "verify-chromium-checkout.ps1") -SourceDir $SourceDir
& (Join-Path $PSScriptRoot "apply-orion-chromium.ps1") -SourceDir $SourceDir -OrionRepo $RepoRoot
$env:PATH = "$DepotTools;$env:PATH"
$OutDir = Join-Path $SourceDir "out\Orion$Configuration"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$IsDebug = if ($Configuration -eq "Debug") { "true" } else { "false" }
$ArgsFile = Join-Path $OutDir "args.gn"
@"
is_debug = $IsDebug
is_component_build = false
is_official_build = false
target_cpu = "x64"
symbol_level = 1
"@ | Set-Content -Path $ArgsFile -Encoding ASCII

Push-Location $SourceDir
try {
    gn gen $OutDir
    if ($LASTEXITCODE -ne 0) { throw "GN generation failed (exit $LASTEXITCODE)." }

    $BuildArgs = @("chrome")
    if ($Jobs -gt 0) { $BuildArgs += "-j$Jobs" }
    autoninja -C $OutDir @BuildArgs
    if ($LASTEXITCODE -ne 0) { throw "Chromium build failed (exit $LASTEXITCODE)." }
} finally {
    Pop-Location
}

Write-Host "Build completed: $OutDir"
if (-not $NoPackage) {
    & (Join-Path $PSScriptRoot "package-orion.ps1") -BuildDir $OutDir -OutputDir (Join-Path $RepoRoot "dist")
}
