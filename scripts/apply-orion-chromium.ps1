[CmdletBinding()]
param(
    [string]$SourceDir = (Join-Path $env:USERPROFILE "OrionChromium\chromium\src"),
    [string]$OrionRepo = (Split-Path $PSScriptRoot -Parent),
    [string]$ExpectedRevision = "f26d35916422bec2c3e3f8447eb6ecd068c43095"
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$SourceDir = [IO.Path]::GetFullPath($SourceDir)
$OrionRepo = [IO.Path]::GetFullPath($OrionRepo)
$actual = (git -C $SourceDir rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or $actual -ne $ExpectedRevision) { throw "Refusing to patch an unpinned Chromium tree. Expected $ExpectedRevision; found $actual." }
$nativeSource = Join-Path $OrionRepo "orion\native"
$uiSource = Join-Path $OrionRepo "orion\ui\newtab"
$target = Join-Path $SourceDir "chrome\browser\ui\webui\orion"
$resources = Join-Path $target "resources"
New-Item -ItemType Directory -Force -Path $resources | Out-Null
Copy-Item (Join-Path $nativeSource "orion_ui.h") $target -Force
Copy-Item (Join-Path $nativeSource "orion_ui.cc") $target -Force
Copy-Item (Join-Path $nativeSource "BUILD.gn") $target -Force
Copy-Item (Join-Path $nativeSource "resources.grd") $target -Force
Copy-Item (Join-Path $uiSource "index.html") (Join-Path $resources "index.html") -Force
Copy-Item (Join-Path $uiSource "orion.css") (Join-Path $resources "orion.css") -Force
Copy-Item (Join-Path $uiSource "orion.js") (Join-Path $resources "orion.js") -Force
function Add-AfterOnce([string]$Path, [string]$Marker, [string]$Addition, [string]$Label) {
  $text = Get-Content -LiteralPath $Path -Raw
  if ($text.Contains($Addition.Trim())) { return }
  if (-not $text.Contains($Marker)) { throw "Could not find integration marker $Label in $Path. No fuzzy edit attempted." }
  $text = $text.Replace($Marker, $Marker + $Addition)
  Set-Content -LiteralPath $Path -Value $text -Encoding UTF8
}
$configFile = Join-Path $SourceDir "chrome\browser\ui\webui\chrome_web_ui_configs.cc"
$include = "`r`n#include `"chrome/browser/ui/webui/orion/orion_ui.h`""
Add-AfterOnce $configFile '#include "chrome/browser/ui/webui/about/about_ui.h"' $include "Orion include"
$registration = "`r`n  map.AddWebUIConfig(std::make_unique<orion::OrionUIConfig>());"
Add-AfterOnce $configFile "  auto& map = content::WebUIConfigMap::GetInstance();" $registration "Orion WebUI registration"
$gnFile = Join-Path $SourceDir "chrome\browser\ui\webui\BUILD.gn"
$dependency = "`r`n    `"//chrome/browser/ui/webui/orion:orion`","
Add-AfterOnce $gnFile '    ":webui",' $dependency "Orion GN dependency"
Write-Host "Orion WebUI sources copied and registration edits applied."
Write-Host "Open chrome://orion in the resulting Chromium build after compiling."
Write-Warning "This first native slice registers chrome://orion; replacing chrome://newtab is a separate integration step."
