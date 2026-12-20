[CmdletBinding()]
param(
    [string]$BuildDir,
    [string]$OutputDir = (Join-Path (Split-Path $PSScriptRoot -Parent) "dist")
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
if ([string]::IsNullOrWhiteSpace($BuildDir)) {
    $BuildDir = Join-Path $env:USERPROFILE "OrionChromium\chromium\src\out\OrionRelease"
}
$BuildDir = [IO.Path]::GetFullPath($BuildDir)
$OutputDir = [IO.Path]::GetFullPath($OutputDir)
$required = @((Join-Path $BuildDir "chrome.exe"), (Join-Path $BuildDir "resources.pak"), (Join-Path $BuildDir "icudtl.dat"), (Join-Path $BuildDir "locales"))
foreach ($item in $required) {
    if (-not (Test-Path -LiteralPath $item)) { throw "Required Chromium runtime file/folder is missing: $item. No archive was created." }
}
$repoRoot = Split-Path $PSScriptRoot -Parent
$versionFile = Join-Path $repoRoot "chromium-version.json"
if (-not (Test-Path -LiteralPath $versionFile)) { throw "chromium-version.json not found." }
$version = Get-Content -LiteralPath $versionFile -Raw | ConvertFrom-Json
$tag = [string]$version.chromium_version
$stage = Join-Path ([IO.Path]::GetTempPath()) ("Orion-Test-" + [guid]::NewGuid().ToString("N"))
$payload = Join-Path $stage "Orion-Test-Win64"
try {
    New-Item -ItemType Directory -Force -Path $payload | Out-Null
    $runtimeFiles = Get-ChildItem -LiteralPath $BuildDir -File | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".exe", ".dll", ".pak", ".dat", ".bin", ".json", ".manifest")
    }
    if (-not ($runtimeFiles | Where-Object { $_.Name -ieq "chrome.exe" })) { throw "chrome.exe was not selected for packaging." }
    foreach ($file in $runtimeFiles) { Copy-Item -LiteralPath $file.FullName -Destination $payload -Force }
    foreach ($directoryName in @("locales", "resources", "swiftshader", "vk_swiftshader")) {
        $sourceDirectory = Join-Path $BuildDir $directoryName
        if (Test-Path -LiteralPath $sourceDirectory -PathType Container) {
            Copy-Item -LiteralPath $sourceDirectory -Destination $payload -Recurse -Force
        }
    }
    $launcher = @'
@echo off
setlocal
set "BROWSER=%~dp0chrome.exe"
if not exist "%BROWSER%" (
  echo Orion Browser executable was not found.
  pause
  exit /b 1
)
set "PROFILE=%LOCALAPPDATA%\OrionBrowser-TestProfile"
if not exist "%PROFILE%" mkdir "%PROFILE%"
start "" "%BROWSER%" --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check
'@
    [IO.File]::WriteAllText((Join-Path $payload "Start-Orion-Test.bat"), $launcher, [Text.Encoding]::ASCII)
    $readme = @"
ORION BROWSER — TEST BUILD
==========================

Chromium version: $tag
Architecture: Windows x64
Build type: Release (non-official developer build)

1. Extract this ZIP to a normal folder.
2. Run Start-Orion-Test.bat.
3. The test uses a separate profile at:
   %LOCALAPPDATA%\OrionBrowser-TestProfile

This does not replace or modify your default browser profile.
To reset the test profile, close Orion and delete that folder.

This is a development build. Some browser features are not implemented yet.
Chrome Web Store installation and local CRX import are NOT included in this
test milestone. Do not use this build for sensitive browsing or passwords.
"@
    [IO.File]::WriteAllText((Join-Path $payload "READ-ME-FIRST.txt"), $readme, [Text.UTF8Encoding]::new($false))
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    $archive = Join-Path $OutputDir "Orion-Test-Win64-$tag.zip"
    if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -Force }
    Compress-Archive -Path (Join-Path $payload "*") -DestinationPath $archive -CompressionLevel Optimal
    $hash = Get-FileHash -LiteralPath $archive -Algorithm SHA256
    $checksumText = "$($hash.Hash)  $(Split-Path $archive -Leaf)" + [Environment]::NewLine
    [IO.File]::WriteAllText("$archive.sha256", $checksumText, [Text.Encoding]::ASCII)
    Write-Host "Test archive created: $archive"
    Write-Host "SHA-256: $($hash.Hash)"
}
finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}
